import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../engine/engine.dart';
import '../main.dart';
import '../models.dart';
import 'common.dart';

enum QuizMode { practice, diagnostic, review, test }

class QuizScreen extends StatefulWidget {
  final QuizMode mode;
  final List<String> topicIds;
  final int count;
  final List<Question>? fixed; // used for review
  final int? timeLimitSeconds;
  final bool delayedFeedback;
  const QuizScreen({super.key, required this.mode, required this.topicIds, this.count = 5, this.fixed, this.timeLimitSeconds, this.delayedFeedback = false});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _Done {
  final Question q;
  final String given;
  final bool ok;
  _Done(this.q, this.given, this.ok);
}

class _QuizScreenState extends State<QuizScreen> {
  late List<String> _plan; // topic per step for adaptive
  int _step = 0;
  Question? _q;
  List<String> _choices = [];
  String? _picked;
  bool _revealed = false;
  bool _locked = false; // prevents double submission
  int _confidence = 0;
  final _numCtl = TextEditingController();
  final _results = <_Done>[];
  final _asked = <String>{};
  final _sw = Stopwatch();
  Timer? _timer;
  int _left = 0;
  bool _finished = false;
  final Map<String, double> _startMastery = {};

  int get _total => widget.fixed?.length ?? widget.count;

  @override
  void initState() {
    super.initState();
    _plan = [for (var i = 0; i < _total; i++) widget.topicIds[i % widget.topicIds.length]];
    for (final t in widget.topicIds) {
      _startMastery[t] = app.stat(t).mastery;
    }
    if (widget.timeLimitSeconds != null) {
      _left = widget.timeLimitSeconds!;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _left--);
        if (_left <= 0) {
          t.cancel();
          _finish();
        }
      });
    }
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _numCtl.dispose();
    super.dispose();
  }

  void _load() {
    final q = widget.fixed != null ? widget.fixed![_step] : app.nextQuestion(_plan[_step], exclude: _asked);
    _asked.add(q.id);
    _q = q;
    _choices = [...q.choices];
    if (!q.isTrueFalse) _choices.shuffle(app.rng);
    _picked = null;
    _revealed = false;
    _locked = false;
    _confidence = 0;
    _numCtl.clear();
    _sw
      ..reset()
      ..start();
  }

  bool _check(String given) {
    final q = _q!;
    if (q.isShort) {
      final a = double.tryParse(given.trim().replaceAll(',', '.'));
      final b = double.tryParse(q.answer);
      if (a != null && b != null) return (a - b).abs() < 1e-6;
      return given.trim().replaceAll(' ', '') == q.answer.replaceAll(' ', '');
    }
    return given == q.answer;
  }

  void _submit(String given) {
    if (_locked) return;
    if (given.trim().isEmpty) return;
    setState(() {
      _locked = true;
      _picked = given;
      final ok = _check(given);
      _sw.stop();
      app.answer(_q!, given, ok, _sw.elapsed.inSeconds, confidence: _confidence);
      _results.add(_Done(_q!, given, ok));
      _revealed = !widget.delayedFeedback && widget.mode != QuizMode.test;
    });
    if (!_revealed) {
      Future.delayed(const Duration(milliseconds: 350), _advance);
    }
  }

  void _advance() {
    if (!mounted || _finished) return;
    if (_step + 1 >= _total) return _finish();
    setState(() {
      _step++;
      _load();
    });
  }

  void _finish() {
    _timer?.cancel();
    if (_finished) return;
    if (widget.mode == QuizMode.diagnostic) {
      app.profile.diagnosticDone = true;
      app.changed();
    }
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _summary(context);
    final q = _q!;
    final s = app.stat(q.topic);
    return Scaffold(
      appBar: AppBar(
        title: Text('${_step + 1} / $_total'),
        actions: [
          if (widget.timeLimitSeconds != null) Padding(padding: const EdgeInsets.all(14), child: Text('${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.bold))),
          TextButton(onPressed: _finish, child: Text(tr('Finish', 'إنهاء'))),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        LinearProgressIndicator(value: _step / _total),
        const SizedBox(height: 14),
        Wrap(spacing: 8, children: [
          Chip(label: Text(topicName(q.topic))),
          Chip(label: Text(tr(['', 'Easy', 'Medium', 'Hard'][q.diff], ['', 'سهل', 'متوسط', 'صعب'][q.diff]))),
          if (q.generated) Chip(label: Text(tr('Generated + checked', 'مولّد ومتحقق منه'))),
        ]),
        if (widget.mode == QuizMode.practice) Padding(padding: const EdgeInsets.only(top: 6), child: Text(Adaptive.why(s, app.ar), style: Theme.of(context).textTheme.bodySmall)),
        const SizedBox(height: 14),
        Text(q.text, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        if (q.isShort)
          Row(children: [
            Expanded(child: TextField(controller: _numCtl, enabled: !_locked, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: InputDecoration(labelText: tr('Your answer', 'إجابتك')), onSubmitted: _submit)),
            const SizedBox(width: 8),
            FilledButton(onPressed: _locked ? null : () => _submit(_numCtl.text), child: Text(tr('Check', 'تحقق'))),
          ])
        else
          for (final c in _choices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _choiceTile(c, q),
            ),
        if (!_locked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              Text(tr('Confidence (optional):', 'مدى ثقتك (اختياري):'), style: Theme.of(context).textTheme.bodySmall),
              for (final i in [1, 2, 3]) ChoiceChip(label: Text(tr(['', 'Guess', 'Think so', 'Sure'][i], ['', 'تخمين', 'أظن', 'متأكد'][i])), selected: _confidence == i, onSelected: (v) => setState(() => _confidence = v ? i : 0)),
            ]),
          ),
        if (_revealed) ...[
          const SizedBox(height: 12),
          Card(
            color: _results.last.ok ? Colors.green.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.10),
            child: Pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_results.last.ok ? tr('Correct', 'صحيح') : '${tr('Not quite. Answer', 'ليست صحيحة. الإجابة')}: ${q.answer}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(q.explanation),
            ])),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _advance, child: Text(_step + 1 >= _total ? tr('See results', 'عرض النتائج') : tr('Next', 'التالي'))),
        ],
      ]),
    );
  }

  Widget _choiceTile(String c, Question q) {
    Color? bg;
    if (_revealed) {
      if (c == q.answer) bg = Colors.green.withValues(alpha: 0.18);
      if (c == _picked && c != q.answer) bg = Colors.red.withValues(alpha: 0.15);
    } else if (_picked == c) {
      bg = Theme.of(context).colorScheme.primaryContainer;
    }
    return Card(color: bg, child: ListTile(title: Text(c), onTap: _locked ? null : () => _submit(c)));
  }

  Widget _summary(BuildContext context) {
    final n = _results.length;
    final ok = _results.where((r) => r.ok).length;
    final byTopic = <String, List<_Done>>{};
    for (final r in _results) {
      byTopic.putIfAbsent(r.q.topic, () => []).add(r);
    }
    final byDiff = <int, List<bool>>{};
    for (final r in _results) {
      byDiff.putIfAbsent(r.q.diff, () => []).add(r.ok);
    }
    final weak = byTopic.entries.where((e) => e.value.where((r) => r.ok).length / e.value.length < 0.6).map((e) => e.key).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('Results', 'النتائج')), automaticallyImplyLeading: false),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: Text(n == 0 ? '-' : '$ok / $n', style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800))),
        Center(child: Text(n == 0 ? tr('No questions answered.', 'لم تجب على أسئلة.') : '${(ok * 100 / n).round()}%')),
        const SizedBox(height: 8),
        if (widget.mode == QuizMode.diagnostic) Text(tr('This estimates what you showed on these questions today. It says nothing about your intelligence.', 'هذا تقدير لما أظهرته في هذه الأسئلة اليوم ولا يقيس ذكاءك.'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 14),
        Section(tr('By topic', 'حسب الموضوع'), Column(children: [
          for (final e in byTopic.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(topicName(e.key))), Text('${e.value.where((r) => r.ok).length}/${e.value.length}')]),
                const SizedBox(height: 4),
                Text('${tr('Mastery', 'الإتقان')}: ${((_startMastery[e.key] ?? 0.3) * 100).round()}% → ${(app.stat(e.key).mastery * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
                MasteryBar(app.stat(e.key).mastery),
              ]),
            ),
        ])),
        if (byDiff.isNotEmpty)
          Section(tr('By difficulty', 'حسب الصعوبة'), Wrap(spacing: 8, children: [
            for (final e in (byDiff.entries.toList()..sort((a, b) => a.key.compareTo(b.key))))
              Chip(label: Text('${tr(['', 'Easy', 'Medium', 'Hard'][e.key], ['', 'سهل', 'متوسط', 'صعب'][e.key])}: ${e.value.where((x) => x).length}/${e.value.length}')),
          ])),
        if (weak.isNotEmpty)
          Section(tr('Suggested next steps', 'الخطوات المقترحة'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final w in weak) Text('• ${tr('Re-read the lesson and practise', 'أعد قراءة الدرس وتدرّب على')} ${topicName(w)}'),
          ])),
        Section(tr('Review your answers', 'راجع إجاباتك'), Column(children: [
          for (final r in _results)
            Card(child: ListTile(
              leading: Icon(r.ok ? Icons.check_circle : Icons.cancel, color: r.ok ? Colors.green : Colors.red),
              title: Text(r.q.text),
              subtitle: Text('${tr('You', 'إجابتك')}: ${r.given}${r.ok ? '' : '\n${tr('Answer', 'الصحيحة')}: ${r.q.answer}'}\n${r.q.explanation}'),
              isThreeLine: true,
            )),
        ])),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Done', 'تم'))),
      ]),
    );
  }
}
