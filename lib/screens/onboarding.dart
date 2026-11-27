import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../data/content.dart';
import '../main.dart';
import 'common.dart';
import 'auth_screen.dart';
import 'shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;
  bool _consent = false;
  final _name = TextEditingController();
  final _grade = TextEditingController();
  final _obj = TextEditingController();
  final Set<String> _subjects = {};
  String _level = 'preparatory';
  String? _error;

  static const _pages = 5;

  void _next() {
    if (_page == 3 && !_consent) {
      setState(() => _error = tr('Please accept to continue.', 'من فضلك وافق للمتابعة.'));
      return;
    }
    if (_page == 4) return _finish();
    setState(() => _error = null);
    _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _finish() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = tr('Enter a display name.', 'اكتب اسم العرض.'));
      return;
    }
    final p = app.profile;
    p.name = name;
    p.level = _level;
    p.grade = _grade.text.trim();
    p.objective = _obj.text.trim();
    p.subjects = _subjects.toList();
    p.onboarded = true;
    p.setupDone = true;
    app.changed();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => Shell.forRole(p.role)));
  }

  @override
  Widget build(BuildContext context) {
    final p = app.profile;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: PageView(
              controller: _pc,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                _info(Icons.psychology, tr('Learning that adapts to you', 'تعلّم يتكيّف معك'),
                    tr('NEUROLEARN watches what you actually answer, estimates what you know topic by topic, and picks your next lesson, question difficulty and review time from that.', 'يتابع NEUROLEARN إجاباتك الفعلية ويقدّر ما تعرفه في كل موضوع، ثم يختار الدرس والصعوبة وموعد المراجعة بناءً على ذلك.')),
                _info(Icons.rule, tr('How the AI works, and its limits', 'كيف يعمل الذكاء وحدوده'),
                    tr('Personalisation uses open maths: Bayesian knowledge tracing, adaptive difficulty and spaced repetition. The tutor is rule-based, not a chatbot, and says when it cannot help. Results estimate what you have shown on these questions, not your intelligence.', 'التخصيص يستخدم رياضيات مفتوحة: تتبع المعرفة بايزي، صعوبة متكيفة، ومراجعة متباعدة. المعلم الذكي يعمل بقواعد وليس شات بوت، ويخبرك عندما لا يستطيع المساعدة. النتائج تقدّر ما أظهرته في هذه الأسئلة وليست قياساً لذكائك.')),
                _roleAndLang(p),
                _privacy(p),
                _setup(),
              ],
            ),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Row(children: [
              Row(children: List.generate(_pages, (i) => Container(margin: const EdgeInsets.all(3), width: i == _page ? 22 : 8, height: 8, decoration: BoxDecoration(color: i == _page ? Theme.of(context).colorScheme.primary : Colors.grey.shade400, borderRadius: BorderRadius.circular(8))))),
              const Spacer(),
              FilledButton(onPressed: _next, child: Text(_page == _pages - 1 ? tr('Start', 'ابدأ') : tr('Next', 'التالي'))),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _info(IconData icon, String title, String body) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 90, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text(body, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ]),
      );

  Widget _roleAndLang(Profile p) => ListView(padding: const EdgeInsets.all(24), children: [
        Text(tr('Language and role', 'اللغة والدور'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: const [ButtonSegment(value: false, label: Text('English')), ButtonSegment(value: true, label: Text('العربية'))],
          selected: {p.ar},
          onSelectionChanged: (s) { p.ar = s.first; app.changed(); },
        ),
        const SizedBox(height: 20),
        Text(tr('I am a...', 'أنا...')),
        const SizedBox(height: 8),
        for (final r in [['student', tr('Student', 'طالب'), Icons.school], ['teacher', tr('Teacher', 'معلم'), Icons.edit_note], ['admin', tr('Administrator', 'مسؤول'), Icons.admin_panel_settings]])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: p.role == r[0] ? Theme.of(context).colorScheme.primaryContainer : null,
              child: ListTile(leading: Icon(r[2] as IconData), title: Text(r[1] as String), trailing: p.role == r[0] ? const Icon(Icons.check_circle) : null, onTap: () { p.role = r[0] as String; app.changed(); }),
            ),
          ),
        Text(tr('Roles are chosen on this device. There is no server, so a role is not a security boundary: anyone holding the phone can change it.', 'الدور يُختار على هذا الجهاز. لا يوجد خادم لذلك الدور ليس حماية أمنية: أي شخص يحمل الهاتف يمكنه تغييره.'), style: Theme.of(context).textTheme.bodySmall),
      ]);

  Widget _privacy(Profile p) => ListView(padding: const EdgeInsets.all(24), children: [
        Text(tr('Accessibility and privacy', 'إمكانية الوصول والخصوصية'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SettingsPanel(),
        const SizedBox(height: 8),
        Text(tr('Your answers, progress and classes are stored only on this phone. Nothing is uploaded. Deleting the app or using Settings > Delete all data removes them.', 'إجاباتك وتقدمك وفصولك محفوظة على هذا الهاتف فقط. لا يتم رفع أي شيء. حذف التطبيق أو "حذف كل البيانات" في الإعدادات يمسحها.')),
        CheckboxListTile(value: _consent, onChanged: (v) => setState(() => _consent = v ?? false), title: Text(tr('I understand the AI limits and agree to store my learning data on this device.', 'أفهم حدود الذكاء الاصطناعي وأوافق على حفظ بيانات تعلمي على هذا الجهاز.'))),
      ]);

  Widget _setup() => ListView(padding: const EdgeInsets.all(24), children: [
        Text(tr('Your profile', 'ملفك الشخصي'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: _name, decoration: InputDecoration(labelText: tr('Display name', 'اسم العرض'))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _level,
          isExpanded: true,
          decoration: InputDecoration(labelText: tr('Educational level', 'المرحلة الدراسية')),
          items: [
            DropdownMenuItem(value: 'primary', child: Text(tr('Primary', 'ابتدائي'))),
            DropdownMenuItem(value: 'preparatory', child: Text(tr('Preparatory', 'إعدادي'))),
            DropdownMenuItem(value: 'secondary', child: Text(tr('Secondary', 'ثانوي'))),
            DropdownMenuItem(value: 'university', child: Text(tr('University / other', 'جامعي / آخر'))),
          ],
          onChanged: (v) => setState(() => _level = v ?? _level),
        ),
        const SizedBox(height: 12),
        TextField(controller: _grade, decoration: InputDecoration(labelText: tr('Grade (optional)', 'الصف (اختياري)'))),
        const SizedBox(height: 12),
        Text(tr('Preferred subjects', 'المواد المفضلة')),
        Wrap(spacing: 8, children: [
          for (final e in subjects.entries)
            FilterChip(label: Text(e.value[app.ar ? 1 : 0]), selected: _subjects.contains(e.key), onSelected: (v) => setState(() => v ? _subjects.add(e.key) : _subjects.remove(e.key))),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _obj, decoration: InputDecoration(labelText: tr('Learning goal (optional)', 'هدف التعلم (اختياري)'))),
        const SizedBox(height: 8),
        ListenableBuilder(listenable: auth, builder: (c, _) => OutlinedButton.icon(
          icon: Icon(auth.signedIn ? Icons.verified_user : Icons.login),
          label: Text(auth.signedIn ? (auth.email ?? '') : tr('Sign in or create account (optional)', 'تسجيل الدخول أو إنشاء حساب (اختياري)')),
          onPressed: () => Navigator.of(c).push(MaterialPageRoute(builder: (_) => const AuthScreen())),
        )),
        const SizedBox(height: 8),
        Text(tr('Leave subjects empty to see all. You can change everything later in Profile.', 'اترك المواد فارغة لعرض الكل. يمكنك تغيير كل شيء لاحقاً من الملف الشخصي.'), style: Theme.of(context).textTheme.bodySmall),
      ]);
}
