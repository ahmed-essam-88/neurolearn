import 'package:material_ui/material_ui.dart';
import '../data/content.dart';
import '../main.dart';
import 'common.dart';

class AdminOverview extends StatelessWidget {
  const AdminOverview({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('Overview', 'نظرة عامة'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(tr('This device only. A cross-school admin console needs a server, which this free build does not have.', 'هذا الجهاز فقط. لوحة إدارة عبر المدارس تحتاج خادماً وهذا الإصدار المجاني لا يملكه.'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _card(context, '${topics.length - app.disabledTopics.length}/${topics.length}', tr('active topics', 'مواضيع مفعّلة')),
          _card(context, '${baseQuestions.length}', tr('built-in questions', 'أسئلة مدمجة')),
          _card(context, '${app.custom.length}', tr('teacher questions', 'أسئلة المعلمين')),
          _card(context, '${app.classes.length}', tr('classes', 'فصول')),
          _card(context, '${app.history.length}', tr('answers logged', 'إجابات مسجلة')),
          _card(context, '${app.srs.length}', tr('cards in review', 'بطاقات في المراجعة')),
        ]),
        const SizedBox(height: 16),
        Section(tr('Content by subject', 'المحتوى حسب المادة'), Column(children: [
          for (final s in subjects.entries)
            ListTile(
              dense: true,
              title: Text(s.value[app.ar ? 1 : 0]),
              subtitle: Text('${topics.where((t) => t.subject == s.key).length} ${tr('topics', 'مواضيع')} · ${app.bank.where((q) => topicById(q.topic).subject == s.key).length} ${tr('questions', 'أسئلة')}'),
            ),
        ])),
        Section(tr('Question difficulty mix', 'توزيع صعوبة الأسئلة'), Wrap(spacing: 8, children: [
          for (final d in [1, 2, 3]) Chip(label: Text('${tr(['', 'Easy', 'Medium', 'Hard'][d], ['', 'سهل', 'متوسط', 'صعب'][d])}: ${app.bank.where((q) => q.diff == d).length}')),
        ])),
      ]),
    );
  }

  Widget _card(BuildContext c, String v, String l) => SizedBox(width: 105, child: Card(child: Pad(Column(children: [Text(v, style: Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), Text(l, textAlign: TextAlign.center, style: Theme.of(c).textTheme.bodySmall)]))));
}

class AdminContent extends StatelessWidget {
  const AdminContent({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('Content and subjects', 'المحتوى والمواد'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(tr('Turn topics on or off for this device. Students will not see disabled topics.', 'فعّل أو عطّل المواضيع على هذا الجهاز. لن يرى الطلاب المواضيع المعطلة.'), style: Theme.of(context).textTheme.bodySmall),
        for (final t in topics)
          SwitchListTile(
            title: Text(t.name(app.ar)),
            subtitle: Text('${subjects[t.subject]![app.ar ? 1 : 0]} · ${app.byTopic(t.id).length} ${tr('questions', 'أسئلة')}${t.prereqs.isEmpty ? '' : ' · ${tr('needs', 'يتطلب')} ${t.prereqs.map(topicName).join(', ')}'}'),
            value: !app.disabledTopics.contains(t.id),
            onChanged: (v) { v ? app.disabledTopics.remove(t.id) : app.disabledTopics.add(t.id); app.changed(); },
          ),
        const SizedBox(height: 10),
        Text(tr('Grade levels and curricula are not configurable in this version: content is a general starter set.', 'المراحل والمناهج غير قابلة للضبط في هذا الإصدار: المحتوى مجموعة عامة للبداية.'), style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
