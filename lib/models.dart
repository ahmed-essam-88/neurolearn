class Topic {
  final String id, subject, nameEn, nameAr, lessonEn, lessonAr;
  final List<String> prereqs;
  final List<List<String>> flash; // [front, back] English flashcards
  const Topic(this.id, this.subject, this.nameEn, this.nameAr, this.prereqs,
      this.lessonEn, this.lessonAr, this.flash);
  String name(bool ar) => ar ? nameAr : nameEn;
  String lesson(bool ar) => ar ? lessonAr : lessonEn;
}

class Question {
  final String id, topic, text, explanation;
  final int diff; // 1 easy .. 3 hard
  final List<String> choices; // empty => numeric short answer
  final String answer; // correct choice text, or numeric string
  final bool generated;
  final bool approved;
  const Question(this.id, this.topic, this.diff, this.text, this.choices,
      this.answer, this.explanation,
      {this.generated = false, this.approved = true});

  bool get isShort => choices.isEmpty;
  bool get isTrueFalse => choices.length == 2 && choices[0] == 'True';

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'diff': diff,
        'text': text,
        'choices': choices,
        'answer': answer,
        'expl': explanation,
        'gen': generated,
        'ok': approved,
      };
  factory Question.fromJson(Map<String, dynamic> j) => Question(
      j['id'],
      j['topic'],
      j['diff'],
      j['text'],
      List<String>.from(j['choices']),
      j['answer'],
      j['expl'],
      generated: j['gen'] ?? false,
      approved: j['ok'] ?? true);
}

class TopicStat {
  double mastery;
  int attempts, correct, seconds, wrongRun, rightRun;
  bool lessonDone;
  int lastPracticed; // ms
  TopicStat(
      {this.mastery = 0.3,
      this.attempts = 0,
      this.correct = 0,
      this.seconds = 0,
      this.wrongRun = 0,
      this.rightRun = 0,
      this.lessonDone = false,
      this.lastPracticed = 0});
  Map<String, dynamic> toJson() => {
        'm': mastery,
        'a': attempts,
        'c': correct,
        's': seconds,
        'w': wrongRun,
        'r': rightRun,
        'l': lessonDone,
        't': lastPracticed
      };
  factory TopicStat.fromJson(Map<String, dynamic> j) => TopicStat(
      mastery: (j['m'] as num).toDouble(),
      attempts: j['a'],
      correct: j['c'],
      seconds: j['s'],
      wrongRun: j['w'],
      rightRun: j['r'],
      lessonDone: j['l'],
      lastPracticed: j['t']);
}

class Attempt {
  final String qid, topic, given;
  final bool correct;
  final int diff, ts, confidence; // confidence 0 = not given, 1..3
  Attempt(this.qid, this.topic, this.correct, this.diff, this.ts,
      {this.given = '', this.confidence = 0});
  Map<String, dynamic> toJson() => {
        'q': qid,
        'tp': topic,
        'ok': correct,
        'd': diff,
        'ts': ts,
        'g': given,
        'cf': confidence
      };
  factory Attempt.fromJson(Map<String, dynamic> j) => Attempt(
      j['q'], j['tp'], j['ok'], j['d'], j['ts'],
      given: j['g'] ?? '', confidence: j['cf'] ?? 0);
}

/// SM-2 style spaced repetition card for one question.
class SrsCard {
  double ease;
  int intervalDays, reps, due; // due in ms
  SrsCard({this.ease = 2.5, this.intervalDays = 0, this.reps = 0, this.due = 0});
  Map<String, dynamic> toJson() =>
      {'e': ease, 'i': intervalDays, 'r': reps, 'd': due};
  factory SrsCard.fromJson(Map<String, dynamic> j) => SrsCard(
      ease: (j['e'] as num).toDouble(),
      intervalDays: j['i'],
      reps: j['r'],
      due: j['d']);
}

class ClassRoom {
  String id, name;
  List<String> topicIds; // assigned topics
  List<Map<String, dynamic>> students; // imported progress reports
  ClassRoom(this.id, this.name, this.topicIds, this.students);
  Map<String, dynamic> toJson() =>
      {'id': id, 'n': name, 't': topicIds, 's': students};
  factory ClassRoom.fromJson(Map<String, dynamic> j) => ClassRoom(
      j['id'],
      j['n'],
      List<String>.from(j['t']),
      (j['s'] as List).map((e) => Map<String, dynamic>.from(e)).toList());
}

class Profile {
  String name, role, level, grade, objective;
  List<String> subjects;
  bool ar, dark, bigText, highContrast, setupDone, onboarded, diagnosticDone;
  Profile(
      {this.name = '',
      this.role = 'student',
      this.level = 'preparatory',
      this.grade = '',
      this.objective = '',
      this.subjects = const [],
      this.ar = false,
      this.dark = false,
      this.bigText = false,
      this.highContrast = false,
      this.setupDone = false,
      this.onboarded = false,
      this.diagnosticDone = false});
  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'level': level,
        'grade': grade,
        'obj': objective,
        'subjects': subjects,
        'ar': ar,
        'dark': dark,
        'big': bigText,
        'hc': highContrast,
        'setup': setupDone,
        'onb': onboarded,
        'diag': diagnosticDone
      };
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
      name: j['name'] ?? '',
      role: j['role'] ?? 'student',
      level: j['level'] ?? 'preparatory',
      grade: j['grade'] ?? '',
      objective: j['obj'] ?? '',
      subjects: List<String>.from(j['subjects'] ?? []),
      ar: j['ar'] ?? false,
      dark: j['dark'] ?? false,
      bigText: j['big'] ?? false,
      highContrast: j['hc'] ?? false,
      setupDone: j['setup'] ?? false,
      onboarded: j['onb'] ?? false,
      diagnosticDone: j['diag'] ?? false);
}
