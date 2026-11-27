import 'package:material_ui/material_ui.dart';
import '../data/content.dart';
import '../engine/engine.dart';
import '../main.dart';
import 'common.dart';
import 'quiz.dart';

String _kindLabel(String k) => switch (k) {
      'lesson' => tr('Start lesson', 'ابدأ الدرس'),
      'practice' => tr('Practise', 'تدرّب'),
      'review' => tr('Review', 'راجع'),
      _ => tr('Fix the basics first', 'قوّ الأساسيات أولاً'),
    };

void openRec(BuildContext c, Rec r) {
  if (r.kind == 'practice') {
    Navigator.push(c, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.practice, topicIds: [r.topicId], count: 5)));
  } else if (r.kind == 'review') {
    final due = app.dueReviews().where((q) => q.topic == r.topicId).toList();
    Navigator.push(c, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.review, topicIds: [r.topicId], fixed: due)));
  } else {
    Navigator.push(c, MaterialPageRoute(builder: (_) => LessonScreen(r.topicId)));
  }
}

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final p = app.profile;
    final now = DateTime.now().millisecondsSinceEpoch;
    final recs = Recommender.recommend(p, app.stats, app.srs, app.bank, now);
    final path = Recommender.path(p, app.stats);
    final hour = DateTime.now().hour;
    final greet = hour < 12 ? tr('Good morning', 'صباح الخير') : (hour < 18 ? tr('Good afternoon', 'مساء الخير') : tr('Good evening', 'مساء الخير'));
    final due = app.dueReviews().length;
    final started = app.stats.entries.where((e) => e.value.attempts > 0).toList()..sort((a, b) => b.value.lastPracticed.compareTo(a.value.lastPracticed));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('$greet, ${p.name}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      if (p.objective.isNotEmpty) Text('${tr('Goal', 'هدفك')}: ${p.objective}'),
      const SizedBox(height: 14),
      if (!p.diagnosticDone)
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Start with a quick check', 'ابدأ باختبار سريع'), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(tr('A short optional diagnostic (about 10 questions) gives the engine a starting point. It estimates what you know today, not how smart you are.', 'اختبار تشخيصي قصير اختياري (حوالي 10 أسئلة) يعطي المحرك نقطة بداية. يقدّر ما تعرفه اليوم وليس ذكاءك.')),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiagnosticSetup())), child: Text(tr('Take diagnostic', 'ابدأ التشخيص'))),
              TextButton(onPressed: () { p.diagnosticDone = true; app.changed(); }, child: Text(tr('Skip', 'تخطّي'))),
            ]),
          ])),
        ),
      const SizedBox(height: 14),
      Section(tr('Today\'s plan', 'خطة اليوم'), recs.isEmpty
          ? Card(child: Pad(Text(tr('You are on track. Pick any topic in Learn.', 'أنت على المسار الصحيح. اختر أي موضوع من تعلّم.'))))
          : Column(children: [
              for (final r in recs.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(child: ListTile(
                    leading: CircleAvatar(child: Icon(r.kind == 'review' ? Icons.replay : (r.kind == 'practice' ? Icons.fitness_center : Icons.menu_book))),
                    title: Text('${_kindLabel(r.kind)}: ${topicName(r.topicId)}'),
                    subtitle: Text('${tr('Why', 'لماذا')}: ${r.reason(app.ar)}'),
                    isThreeLine: true,
                    onTap: () => openRec(context, r),
                  )),
                ),
            ])),
      if (due > 0) Section(tr('Spaced review', 'مراجعة متباعدة'), Card(child: ListTile(leading: const Icon(Icons.alarm), title: Text(tr('$due question(s) due', '$due سؤال مستحق')), subtitle: Text(tr('Questions you missed come back on a schedule.', 'الأسئلة التي أخطأت فيها تعود حسب جدول.')), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.review, topicIds: const ['math_frac'], fixed: app.dueReviews())))))),
      Section(tr('Continue learning', 'أكمل التعلم'), started.isEmpty
          ? Text(tr('Nothing started yet.', 'لم تبدأ شيئاً بعد.'))
          : Column(children: [
              for (final e in started.take(3))
                Card(child: ListTile(title: Text(topicName(e.key)), subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: MasteryBar(e.value.mastery)), trailing: Text('${(e.value.mastery * 100).round()}%'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TopicScreen(e.key))))),
            ])),
      Section(tr('Learning path', 'مسار التعلم'), Column(children: [
        for (var i = 0; i < path.length; i++)
          ListTile(
            dense: true,
            leading: CircleAvatar(radius: 13, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
            title: Text(topicName(path[i])),
            subtitle: Text(topicById(path[i]).prereqs.isEmpty ? tr('No prerequisites', 'بدون متطلبات سابقة') : '${tr('After', 'بعد')}: ${topicById(path[i]).prereqs.map(topicName).join(', ')}'),
            trailing: SizedBox(width: 60, child: MasteryBar(app.stat(path[i]).mastery)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TopicScreen(path[i]))),
          ),
      ])),
      Section(tr('Overall mastery', 'الإتقان العام'), Row(children: [Expanded(child: MasteryBar(app.overallMastery, height: 12)), const SizedBox(width: 10), Text('${(app.overallMastery * 100).round()}%')])),
    ]);
  }
}

class DiagnosticSetup extends StatelessWidget {
  DiagnosticSetup({super.key});
  @override
  Widget build(BuildContext context) {
    final ids = app.activeTopics.where((t) => app.profile.subjects.isEmpty || app.profile.subjects.contains(t.subject)).map((t) => t.id).toList();
    return QuizScreen(mode: QuizMode.diagnostic, topicIds: ids, count: ids.length < 5 ? ids.length * 2 : 10);
  }
}

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr('Learn', 'تعلّم'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      for (final s in subjects.entries) ...[
        if (app.activeTopics.any((t) => t.subject == s.key)) Section(s.value[app.ar ? 1 : 0], Column(children: [
          for (final t in app.activeTopics.where((t) => t.subject == s.key))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(child: ListTile(
                title: Text(t.name(app.ar)),
                subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: MasteryBar(app.stat(t.id).mastery)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [if (app.stat(t.id).lessonDone) const Icon(Icons.check_circle, color: Colors.green, size: 18), const SizedBox(width: 6), Text('${(app.stat(t.id).mastery * 100).round()}%')]),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TopicScreen(t.id))),
              )),
            ),
        ])),
      ],
    ]);
  }
}

class TopicScreen extends StatelessWidget {
  final String id;
  const TopicScreen(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = topicById(id);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.stat(id);
        final weakPre = t.prereqs.where((p) => app.stat(p).mastery < 0.6).toList();
        return Scaffold(
          appBar: AppBar(title: Text(t.name(app.ar))),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Text('${tr('Mastery', 'الإتقان')}: ${(s.mastery * 100).round()}%  |  ${tr('Retention estimate', 'تقدير الاحتفاظ')}: ${(app.retention(id) * 100).round()}%'),
            const SizedBox(height: 6),
            MasteryBar(s.mastery, height: 12),
            const SizedBox(height: 6),
            Text('${tr('Answered', 'أجبت')} ${s.attempts}  ·  ${tr('Correct', 'صحيحة')} ${s.correct}  ·  ${(s.seconds / 60).toStringAsFixed(1)} ${tr('min', 'دقيقة')}', style: Theme.of(context).textTheme.bodySmall),
            if (weakPre.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Card(color: Colors.orange.withValues(alpha: 0.15), child: Pad(Text('${tr('Prerequisite to strengthen', 'متطلب سابق يحتاج تقوية')}: ${weakPre.map(topicName).join(', ')}')))),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: FilledButton.icon(icon: const Icon(Icons.menu_book), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(id))), label: Text(tr('Lesson', 'الدرس')))),
              const SizedBox(width: 8),
              Expanded(child: FilledButton.tonalIcon(icon: const Icon(Icons.fitness_center), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.practice, topicIds: [id], count: 5))), label: Text(tr('Practise', 'تدرّب')))),
            ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(icon: const Icon(Icons.timer), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.test, topicIds: [id], count: 6, timeLimitSeconds: 300, delayedFeedback: true))), label: Text(tr('Timed test (5 min, feedback at the end)', 'اختبار مؤقت (5 دقائق، النتائج في النهاية)'))),
            const SizedBox(height: 14),
            Section(tr('Flashcards', 'بطاقات'), Column(children: [for (final f in t.flash) _Flash(f[0], f[1])])),
          ]),
        );
      },
    );
  }
}

class _Flash extends StatefulWidget {
  final String q, a;
  const _Flash(this.q, this.a);
  @override
  State<_Flash> createState() => _FlashState();
}

class _FlashState extends State<_Flash> {
  bool _show = false;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(child: ListTile(title: Text(widget.q), subtitle: _show ? Text(widget.a) : Text(tr('Tap to reveal', 'اضغط للإظهار')), onTap: () => setState(() => _show = !_show))),
      );
}

class LessonScreen extends StatelessWidget {
  final String id;
  const LessonScreen(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = topicById(id);
    final paras = t.lesson(app.ar).split('\n\n');
    return Scaffold(
      appBar: AppBar(title: Text(t.name(app.ar))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(paras.first, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
        if (paras.length > 1) ...[
          const SizedBox(height: 14),
          Card(color: Theme.of(context).colorScheme.secondaryContainer, child: Pad(Text(paras.last, style: Theme.of(context).textTheme.bodyLarge))),
        ],
        const SizedBox(height: 14),
        Section(tr('Key concepts', 'أهم المفاهيم'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final f in t.flash) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• ${f[0]}  →  ${f[1]}'))])),
        const SizedBox(height: 6),
        Text(tr('Lesson text is written for this app and kept short. Use your textbook for full detail.', 'نص الدرس مكتوب لهذا التطبيق ومختصر. ارجع لكتابك للتفاصيل الكاملة.'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () {
            app.completeLesson(id);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.practice, topicIds: [id], count: 4)));
          },
          child: Text(tr('I read it: try 4 questions', 'قرأته: جرّب 4 أسئلة')),
        ),
        TextButton(onPressed: () { app.completeLesson(id); Navigator.pop(context); }, child: Text(tr('Mark as done', 'تمّ'))),
      ]),
    );
  }
}

class ReviewTab extends StatelessWidget {
  const ReviewTab({super.key});
  @override
  Widget build(BuildContext context) {
    final due = app.dueReviews();
    final weak = app.activeTopics.where((t) => app.stat(t.id).attempts > 0 && app.stat(t.id).mastery < 0.7).toList()..sort((a, b) => app.stat(a.id).mastery.compareTo(app.stat(b.id).mastery));
    final mistakes = app.history.reversed.where((a) => !a.correct).map((a) => a.qid).toSet();
    final missed = app.bank.where((q) => mistakes.contains(q.id)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr('Review', 'مراجعة'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Card(child: ListTile(
        leading: const Icon(Icons.alarm),
        title: Text(tr('Due today: ${due.length}', 'مستحق اليوم: ${due.length}')),
        subtitle: Text(tr('Missed questions return after 1, 3, then longer gaps (SM-2 schedule).', 'الأسئلة الخاطئة تعود بعد يوم ثم 3 أيام ثم فترات أطول (جدول SM-2).')),
        onTap: due.isEmpty ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.review, topicIds: [due.first.topic], fixed: due))),
      )),
      const SizedBox(height: 10),
      Card(child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(tr('Redo my mistakes (${missed.length})', 'أعد أخطائي (${missed.length})')),
        onTap: missed.isEmpty ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.review, topicIds: [missed.first.topic], fixed: (missed..shuffle(app.rng)).take(8).toList()))),
      )),
      const SizedBox(height: 16),
      Section(tr('Weak topics', 'مواضيع ضعيفة'), weak.isEmpty
          ? Text(tr('None yet. Practise some topics first.', 'لا شيء بعد. تدرّب على بعض المواضيع أولاً.'))
          : Column(children: [for (final t in weak) Card(child: ListTile(title: Text(t.name(app.ar)), subtitle: MasteryBar(app.stat(t.id).mastery), trailing: Text('${(app.stat(t.id).mastery * 100).round()}%'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(mode: QuizMode.practice, topicIds: [t.id], count: 5)))))])),
      Section(tr('Past attempts', 'محاولات سابقة'), Column(children: [
        for (final a in app.history.reversed.take(12))
          ListTile(dense: true, leading: Icon(a.correct ? Icons.check_circle : Icons.cancel, color: a.correct ? Colors.green : Colors.red, size: 20), title: Text(topicName(a.topic)), subtitle: Text(DateTime.fromMillisecondsSinceEpoch(a.ts).toString().substring(0, 16))),
      ])),
    ]);
  }
}
