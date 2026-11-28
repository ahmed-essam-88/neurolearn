import 'package:flutter/services.dart';
import 'auth_screen.dart';
import 'package:material_ui/material_ui.dart';
import '../data/content.dart';
import '../main.dart';
import 'common.dart';
import 'splash.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final totalAns = app.history.length;
    final ok = app.history.where((a) => a.correct).length;
    final mist = app.commonMistakes();
    // last 7 days activity
    final now = DateTime.now();
    final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
    final counts = days.map((d) => app.history.where((a) {
          final t = DateTime.fromMillisecondsSinceEpoch(a.ts);
          return t.year == d.year && t.month == d.month && t.day == d.day;
        }).length).toList();
    final maxC = counts.fold<int>(1, (m, c) => c > m ? c : m);
    final badges = <(String, bool)>[
      (tr('First 10 answers', 'أول 10 إجابات'), totalAns >= 10),
      (tr('50 answers', '50 إجابة'), totalAns >= 50),
      (tr('A topic at 80% mastery', 'موضوع بإتقان 80%'), app.stats.values.any((s) => s.mastery >= 0.8)),
      (tr('3 lessons completed', '3 دروس مكتملة'), app.stats.values.where((s) => s.lessonDone).length >= 3),
      (tr('Fixed a mistake in review', 'صحّحت خطأ في المراجعة'), app.srs.values.any((c) => c.reps >= 1)),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr('Progress', 'تقدمي'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Row(children: [
        _stat(context, '$totalAns', tr('answers', 'إجابة')),
        const SizedBox(width: 8),
        _stat(context, totalAns == 0 ? '-' : '${(ok * 100 / totalAns).round()}%', tr('correct', 'صحيحة')),
        const SizedBox(width: 8),
        _stat(context, (app.studySeconds / 60).toStringAsFixed(0), tr('minutes', 'دقيقة')),
      ]),
      const SizedBox(height: 16),
      Section(tr('Last 7 days (answers)', 'آخر 7 أيام (إجابات)'), SizedBox(
        height: 110,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          for (var i = 0; i < 7; i++)
            Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('${counts[i]}', style: const TextStyle(fontSize: 11)),
              Container(width: 26, height: 6 + 70.0 * counts[i] / maxC, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(6))),
              const SizedBox(height: 4),
              Text('${days[i].day}', style: const TextStyle(fontSize: 11)),
            ]),
        ]),
      )),
      Section(tr('Knowledge map', 'خريطة المعرفة'), Column(children: [
        for (final t in app.activeTopics)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text(t.name(app.ar))), Text(app.stat(t.id).attempts == 0 ? tr('not started', 'لم يبدأ') : '${(app.stat(t.id).mastery * 100).round()}%')]),
              const SizedBox(height: 3),
              MasteryBar(app.stat(t.id).mastery),
            ]),
          ),
        Text(tr('Mastery is an estimate from your answers (Bayesian knowledge tracing). It starts at 30% for every topic.', 'الإتقان تقدير من إجاباتك (تتبع المعرفة البايزي). يبدأ من 30% لكل موضوع.'), style: Theme.of(context).textTheme.bodySmall),
      ])),
      if (mist.isNotEmpty) Section(tr('Where you slip most', 'أكثر مواضع أخطائك'), Column(children: [for (final m in mist) ListTile(dense: true, title: Text(topicName(m.key)), trailing: Text('${m.value} ${tr('mistakes', 'خطأ')}'))])),
      Section(tr('Achievements', 'الإنجازات'), Wrap(spacing: 8, runSpacing: 8, children: [for (final b in badges) Chip(avatar: Icon(b.$2 ? Icons.emoji_events : Icons.lock_outline, size: 18, color: b.$2 ? Colors.amber : null), label: Text(b.$1))])),
      Section(tr('Share with my teacher', 'شارك مع معلمي'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Creates a text code with your name and topic scores only (no answers, no chats). Send it to your teacher yourself.', 'ينشئ كوداً نصياً فيه اسمك ودرجات المواضيع فقط (بدون إجابات أو محادثات). أرسله لمعلمك بنفسك.')),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.copy),
          label: Text(tr('Copy progress code', 'انسخ كود التقدم')),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: app.reportCode()));
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Copied. Paste it in a message to your teacher.', 'تم النسخ. الصقه في رسالة لمعلمك.'))));
          },
        ),
      ])),
      const ProfileSettings(embedded: true),
    ]);
  }

  Widget _stat(BuildContext c, String v, String l) => Expanded(
        child: Card(child: Pad(Column(children: [Text(v, style: Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)), Text(l, style: Theme.of(c).textTheme.bodySmall)]))),
      );
}

class ProfileSettings extends StatefulWidget {
  final bool embedded;
  const ProfileSettings({super.key, this.embedded = false});
  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  late final _name = TextEditingController(text: app.profile.name);
  late final _obj = TextEditingController(text: app.profile.objective);

  @override
  Widget build(BuildContext context) {
    final p = app.profile;
    final body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Section(tr('Profile (editable)', 'الملف الشخصي (قابل للتعديل)'), Column(children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: tr('Display name', 'اسم العرض')), onChanged: (v) { p.name = v; app.changed(); }),
        const SizedBox(height: 10),
        TextField(controller: _obj, decoration: InputDecoration(labelText: tr('Learning goal', 'هدف التعلم')), onChanged: (v) { p.objective = v; app.changed(); }),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final e in subjects.entries)
            FilterChip(label: Text(e.value[app.ar ? 1 : 0]), selected: p.subjects.contains(e.key), onSelected: (v) { final l = [...p.subjects]; v ? l.add(e.key) : l.remove(e.key); p.subjects = l; app.changed(); }),
        ]),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: [ButtonSegment(value: 'student', label: Text(tr('Student', 'طالب'))), ButtonSegment(value: 'teacher', label: Text(tr('Teacher', 'معلم'))), ButtonSegment(value: 'admin', label: Text(tr('Admin', 'مسؤول')))],
          selected: {p.role},
          onSelectionChanged: (s) { p.role = s.first; app.changed(); },
        ),
      ])),
      Section(tr('Account', 'الحساب'), ListenableBuilder(listenable: auth, builder: (c, _) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(auth.signedIn ? Icons.verified_user : Icons.person_outline),
        title: Text(auth.signedIn ? (auth.email ?? '') : tr('Guest (no account)', 'ضيف (بدون حساب)')),
        subtitle: Text(auth.signedIn ? tr('Tap to manage', 'اضغط للإدارة') : tr('Sign in or create an account (optional)', 'سجّل الدخول أو أنشئ حساباً (اختياري)')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(c).push(MaterialPageRoute(builder: (_) => const AuthScreen())),
      ))),
      Section(tr('Settings', 'الإعدادات'), const SettingsPanel()),
      Section(tr('How personalisation works', 'كيف يعمل التخصيص'), Text(tr(
          'Mastery: Bayesian knowledge tracing (learn 0.15, guess 0.2, slip 0.1; fixed defaults, not trained on data).\nDifficulty: easy below 45% mastery, medium below 75%, hard above; moves up after 3 correct in a row, down after 2 wrong.\nReview: SM-2 spaced repetition for missed questions.\nRecommendations: rules on prerequisites, mastery gaps and due reviews. Each one shows its reason.\nNo data leaves this phone.',
          'الإتقان: تتبع المعرفة البايزي (تعلم 0.15، تخمين 0.2، زلة 0.1؛ قيم افتراضية ثابتة وليست مدرّبة على بيانات).\nالصعوبة: سهلة تحت 45% إتقان، متوسطة تحت 75%، صعبة فوق ذلك؛ ترتفع بعد 3 صحيحة متتالية وتنخفض بعد خطأين.\nالمراجعة: التكرار المتباعد SM-2 للأسئلة الخاطئة.\nالتوصيات: قواعد على المتطلبات السابقة وفجوات الإتقان والمراجعات المستحقة، ولكل توصية سببها.\nلا تغادر أي بيانات هذا الهاتف.'))),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        icon: const Icon(Icons.delete_forever),
        label: Text(tr('Delete all data', 'حذف كل البيانات')),
        onPressed: () => confirmReset(context, () => Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SplashScreen()), (_) => false)),
      ),
      const SizedBox(height: 8),
      Text('${tr('Developer', 'المطوّر')}: احمد عصام محمد توفيق حسن', style: Theme.of(context).textTheme.bodySmall),
      Text('NEUROLEARN v0.1', style: Theme.of(context).textTheme.bodySmall),
    ]);
    if (widget.embedded) return body;
    return ListView(padding: const EdgeInsets.all(16), children: [body]);
  }
}
