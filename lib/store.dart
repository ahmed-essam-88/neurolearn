import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/content.dart';
import 'engine/engine.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  Profile profile = Profile();
  final Map<String, TopicStat> stats = {};
  final List<Attempt> history = [];
  final Map<String, SrsCard> srs = {};
  final List<Question> custom = [];
  final List<ClassRoom> classes = [];
  final Set<String> disabledTopics = {};
  final Map<String, int> flashDue = {}; // "topic|index" -> due ms
  int studySeconds = 0;
  SharedPreferences? _p;
  final Random rng = Random();

  bool get ar => profile.ar;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final raw = _p!.getString('state');
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      profile = Profile.fromJson(j['profile']);
      (j['stats'] as Map).forEach((k, v) => stats[k] = TopicStat.fromJson(Map<String, dynamic>.from(v)));
      history.addAll((j['history'] as List).map((e) => Attempt.fromJson(Map<String, dynamic>.from(e))));
      (j['srs'] as Map).forEach((k, v) => srs[k] = SrsCard.fromJson(Map<String, dynamic>.from(v)));
      custom.addAll((j['custom'] as List).map((e) => Question.fromJson(Map<String, dynamic>.from(e))));
      classes.addAll((j['classes'] as List).map((e) => ClassRoom.fromJson(Map<String, dynamic>.from(e))));
      disabledTopics.addAll(List<String>.from(j['disabled'] ?? []));
      (j['flash'] as Map?)?.forEach((k, v) => flashDue[k] = v);
      studySeconds = j['study'] ?? 0;
    } catch (_) {
      // Corrupt data: start fresh rather than crash.
    }
  }

  Future<void> save() async {
    final j = {
      'profile': profile.toJson(),
      'stats': stats.map((k, v) => MapEntry(k, v.toJson())),
      'history': history.length > 2000 ? history.sublist(history.length - 2000).map((e) => e.toJson()).toList() : history.map((e) => e.toJson()).toList(),
      'srs': srs.map((k, v) => MapEntry(k, v.toJson())),
      'custom': custom.map((e) => e.toJson()).toList(),
      'classes': classes.map((e) => e.toJson()).toList(),
      'disabled': disabledTopics.toList(),
      'flash': flashDue,
      'study': studySeconds,
    };
    await (_p ??= await SharedPreferences.getInstance()).setString('state', jsonEncode(j));
  }

  void changed() {
    notifyListeners();
    save();
  }

  TopicStat stat(String id) => stats.putIfAbsent(id, () => TopicStat());

  List<Topic> get activeTopics => topics.where((t) => !disabledTopics.contains(t.id)).toList();

  List<Question> get bank => [...baseQuestions, ...custom.where((q) => q.approved)];

  List<Question> byTopic(String id) => bank.where((q) => q.topic == id).toList();

  double get overallMastery {
    final ts = activeTopics.where((t) => profile.subjects.isEmpty || profile.subjects.contains(t.subject));
    if (ts.isEmpty) return 0;
    return ts.map((t) => stat(t.id).mastery).reduce((a, b) => a + b) / ts.length;
  }

  /// Picks the next question for a topic at the adaptive difficulty, avoiding
  /// the most recently asked ones. Uses generator for math when available.
  Question nextQuestion(String topicId, {Set<String> exclude = const {}}) {
    final s = stat(topicId);
    final d = Adaptive.difficulty(s);
    if (QGen.canGenerate(topicId) && rng.nextInt(3) == 0) {
      final g = QGen.generate(topicId, d, rng);
      if (g != null) return g;
    }
    final pool = byTopic(topicId).where((q) => !exclude.contains(q.id)).toList();
    final fresh = pool.isEmpty ? byTopic(topicId) : pool;
    final recentIds = history.reversed.take(6).map((a) => a.qid).toSet();
    var cands = fresh.where((q) => q.diff == d && !recentIds.contains(q.id)).toList();
    if (cands.isEmpty) cands = fresh.where((q) => (q.diff - d).abs() <= 1 && !recentIds.contains(q.id)).toList();
    if (cands.isEmpty) cands = fresh;
    return cands[rng.nextInt(cands.length)];
  }

  List<Question> dueReviews() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return bank.where((q) => srs[q.id] != null && srs[q.id]!.due <= now).toList();
  }

  /// Records an answer. Returns the new mastery.
  double answer(Question q, String given, bool correct, int seconds, {int confidence = 0}) {
    final s = stat(q.topic);
    s.mastery = Bkt.update(s.mastery, correct, choices: q.isShort ? 0 : q.choices.length);
    s.attempts++;
    if (correct) {
      s.correct++;
      s.rightRun++;
      s.wrongRun = 0;
    } else {
      s.wrongRun++;
      s.rightRun = 0;
    }
    s.seconds += seconds;
    studySeconds += seconds;
    final now = DateTime.now().millisecondsSinceEpoch;
    s.lastPracticed = now;
    history.add(Attempt(q.id, q.topic, correct, q.diff, now, given: given, confidence: confidence));
    if (!q.generated) {
      final c = srs.putIfAbsent(q.id, () => SrsCard());
      // Only schedule reviews for questions that were missed, or that are already tracked.
      if (!correct || c.reps > 0) Srs.review(c, correct, now);
      if (correct && c.reps == 0) srs.remove(q.id);
    }
    changed();
    return s.mastery;
  }

  void completeLesson(String topicId) {
    stat(topicId).lessonDone = true;
    changed();
  }

  /// Knowledge-forgetting estimate: mastery shown decays only in the
  /// "retention" view, never in the stored value.
  double retention(String topicId) {
    final s = stat(topicId);
    if (s.lastPracticed == 0) return s.mastery;
    final days = (DateTime.now().millisecondsSinceEpoch - s.lastPracticed) / 86400000;
    return s.mastery * exp(-days / 30);
  }

  List<MapEntry<String, int>> commonMistakes() {
    final m = <String, int>{};
    for (final a in history.where((a) => !a.correct)) {
      m[a.topic] = (m[a.topic] ?? 0) + 1;
    }
    final l = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return l.take(3).toList();
  }

  // ---- Student progress report code (for teachers, no server needed) ----
  String reportCode() {
    final j = {
      'v': 1,
      'name': profile.name,
      'ts': DateTime.now().millisecondsSinceEpoch,
      'topics': {
        for (final t in topics)
          if (stat(t.id).attempts > 0)
            t.id: {'m': double.parse(stat(t.id).mastery.toStringAsFixed(2)), 'a': stat(t.id).attempts, 'c': stat(t.id).correct}
      }
    };
    return base64Url.encode(utf8.encode(jsonEncode(j)));
  }

  static Map<String, dynamic>? parseReport(String code) {
    try {
      final j = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(code.trim())))) as Map<String, dynamic>;
      if (j['v'] != 1 || j['name'] == null || j['topics'] == null) return null;
      return j;
    } catch (_) {
      return null;
    }
  }

  void addCustomQuestion(Question q) {
    custom.add(q);
    changed();
  }

  Future<void> resetAll() async {
    profile = Profile();
    stats.clear();
    history.clear();
    srs.clear();
    custom.clear();
    classes.clear();
    disabledTopics.clear();
    flashDue.clear();
    studySeconds = 0;
    await (_p ??= await SharedPreferences.getInstance()).remove('state');
    notifyListeners();
  }
}
