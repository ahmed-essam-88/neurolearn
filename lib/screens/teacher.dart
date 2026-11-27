import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/content.dart';
import '../engine/engine.dart';
import '../main.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';

class TeacherClasses extends StatefulWidget {
  const TeacherClasses({super.key});
  @override
  State<TeacherClasses> createState() => _TeacherClassesState();
}

class _TeacherClassesState extends State<TeacherClasses> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('Classes', 'الفصول'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(tr('Classes live on this device. Students send you a progress code; paste it into a class to see their results. There is no server, so nothing syncs automatically.', 'الفصول محفوظة على هذا الجهاز. يرسل لك الطلاب كود التقدم، الصقه في الفصل لترى نتائجهم. لا يوجد خادم لذلك لا توجد مزامنة تلقائية.'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        FilledButton.icon(icon: const Icon(Icons.add), label: Text(tr('Create class', 'إنشاء فصل')), onPressed: _create),
        const SizedBox(height: 12),
        for (final c in app.classes)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(child: ListTile(
              leading: const Icon(Icons.groups),
              title: Text(c.name),
              subtitle: Text('${c.students.length} ${tr('students', 'طالب')} · ${c.topicIds.length} ${tr('assigned topics', 'موضوع مُسند')}'),
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () { app.classes.remove(c); app.changed(); }),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClassDetail(c))),
            )),
          ),
      ]),
    );
  }

  Future<void> _create() async {
    final ctl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Class name', 'اسم الفصل')),
        content: TextField(controller: ctl, autofocus: true),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Cancel', 'إلغاء'))), FilledButton(onPressed: () => Navigator.pop(c, ctl.text.trim()), child: Text(tr('Create', 'إنشاء')))],
      ),
    );
    if (name != null && name.isNotEmpty) {
      app.classes.add(ClassRoom(DateTime.now().millisecondsSinceEpoch.toString(), name, [], []));
      app.changed();
    }
  }
}

class ClassDetail extends StatefulWidget {
  final ClassRoom c;
  const ClassDetail(this.c, {super.key});
  @override
  State<ClassDetail> createState() => _ClassDetailState();
}

class _ClassDetailState extends State<ClassDetail> {
  final _code = TextEditingController();
  String? _msg;

  void _import() {
    final j = AppState.parseReport(_code.text);
    if (j == null) {
      setState(() => _msg = tr('That is not a valid progress code.', 'هذا ليس كود تقدم صحيحاً.'));
      return;
    }
    final c = widget.c;
    c.students.removeWhere((s) => s['name'] == j['name']);
    c.students.add(j);
    app.changed();
    setState(() {
      _msg = tr('Added ${j['name']}.', 'تمت إضافة ${j['name']}.');
      _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    // per-topic average mastery over students who have data
    final avg = <String, double>{};
    final count = <String, int>{};
    for (final s in c.students) {
      (s['topics'] as Map).forEach((k, v) {
        avg[k] = (avg[k] ?? 0) + (v['m'] as num).toDouble();
        count[k] = (count[k] ?? 0) + 1;
      });
    }
    avg.updateAll((k, v) => v / count[k]!);
    final gaps = avg.entries.where((e) => e.value < 0.6).toList()..sort((a, b) => a.value.compareTo(b.value));
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Section(tr('Assigned topics', 'المواضيع المسندة'), Wrap(spacing: 8, children: [
          for (final t in topics)
            FilterChip(label: Text(t.name(app.ar)), selected: c.topicIds.contains(t.id), onSelected: (v) { setState(() => v ? c.topicIds.add(t.id) : c.topicIds.remove(t.id)); app.changed(); }),
        ])),
        Section(tr('Add a student result', 'أضف نتيجة طالب'), Column(children: [
          TextField(controller: _code, minLines: 1, maxLines: 3, decoration: InputDecoration(labelText: tr('Paste progress code', 'الصق كود التقدم'), suffixIcon: IconButton(icon: const Icon(Icons.paste), onPressed: () async { final d = await Clipboard.getData('text/plain'); if (d?.text != null) setState(() => _code.text = d!.text!); }))),
          const SizedBox(height: 8),
          Align(alignment: AlignmentDirectional.centerStart, child: FilledButton(onPressed: _import, child: Text(tr('Add', 'إضافة')))),
          if (_msg != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_msg!)),
        ])),
        Section(tr('Topics needing more instruction', 'مواضيع تحتاج شرحاً إضافياً'), gaps.isEmpty
            ? Text(c.students.isEmpty ? tr('Add student results to see gaps.', 'أضف نتائج الطلاب لرؤية الفجوات.') : tr('No topic is below 60% on average.', 'لا يوجد موضوع أقل من 60% في المتوسط.'))
            : Column(children: [for (final g in gaps) ListTile(dense: true, title: Text(topicName(g.key)), subtitle: MasteryBar(g.value), trailing: Text('${(g.value * 100).round()}% (${count[g.key]})'))])),
        Section(tr('Class performance by topic', 'أداء الفصل حسب الموضوع'), Column(children: [
          for (final e in avg.entries) ListTile(dense: true, title: Text(topicName(e.key)), subtitle: MasteryBar(e.value), trailing: Text('${(e.value * 100).round()}%')),
        ])),
        Section(tr('Students', 'الطلاب'), Column(children: [
          for (final s in c.students)
            Card(child: ExpansionTile(
              title: Text('${s['name']}'),
              subtitle: Text(DateTime.fromMillisecondsSinceEpoch(s['ts']).toString().substring(0, 16)),
              children: [
                for (final e in (s['topics'] as Map).entries)
                  ListTile(dense: true, title: Text(topicName(e.key)), subtitle: MasteryBar((e.value['m'] as num).toDouble()), trailing: Text('${e.value['c']}/${e.value['a']}')),
                TextButton(onPressed: () { setState(() => c.students.remove(s)); app.changed(); }, child: Text(tr('Remove', 'إزالة'))),
              ],
            )),
        ])),
        Text(tr('Private student chats are never included in progress codes.', 'محادثات الطلاب الخاصة لا تُدرج أبداً في أكواد التقدم.'), style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class QuestionBank extends StatefulWidget {
  const QuestionBank({super.key});
  @override
  State<QuestionBank> createState() => _QuestionBankState();
}

class _QuestionBankState extends State<QuestionBank> {
  String _topic = topics.first.id;
  final _text = TextEditingController();
  final _ans = TextEditingController();
  final _wrong = TextEditingController();
  final _expl = TextEditingController();
  int _diff = 2;
  Question? _gen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('Question bank', 'بنك الأسئلة'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _topic,
          isExpanded: true,
          items: [for (final t in topics) DropdownMenuItem(value: t.id, child: Text(t.name(app.ar)))],
          onChanged: (v) => setState(() { _topic = v!; _gen = null; }),
        ),
        const SizedBox(height: 14),
        Section(tr('Generate and review', 'ولّد وراجع'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('Maths topics only. The answer is re-computed by a second method before the question is shown. You approve it before it joins the bank.', 'مواضيع الرياضيات فقط. يُعاد حساب الإجابة بطريقة ثانية قبل عرض السؤال. أنت توافق عليه قبل دخوله البنك.'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: QGen.canGenerate(_topic) ? () => setState(() => _gen = QGen.generate(_topic, _diff, app.rng)) : null,
            child: Text(QGen.canGenerate(_topic) ? tr('Generate a question', 'ولّد سؤالاً') : tr('Not available for this topic', 'غير متاح لهذا الموضوع')),
          ),
          if (_gen != null) Card(child: Pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_gen!.text, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${tr('Answer', 'الإجابة')}: ${_gen!.answer}'),
            Text(_gen!.explanation),
            Row(children: [
              TextButton(onPressed: () { app.addCustomQuestion(Question('c${DateTime.now().microsecondsSinceEpoch}', _gen!.topic, _gen!.diff, _gen!.text, [], _gen!.answer, _gen!.explanation)); setState(() => _gen = null); }, child: Text(tr('Approve and add', 'وافق وأضف'))),
              TextButton(onPressed: () => setState(() => _gen = null), child: Text(tr('Discard', 'تجاهل'))),
            ]),
          ]))),
        ])),
        Section(tr('Write your own (multiple choice)', 'اكتب سؤالك (اختيار من متعدد)'), Column(children: [
          TextField(controller: _text, decoration: InputDecoration(labelText: tr('Question', 'السؤال'))),
          const SizedBox(height: 8),
          TextField(controller: _ans, decoration: InputDecoration(labelText: tr('Correct answer', 'الإجابة الصحيحة'))),
          const SizedBox(height: 8),
          TextField(controller: _wrong, decoration: InputDecoration(labelText: tr('Wrong options (one per line, 1 to 3)', 'خيارات خاطئة (واحد في كل سطر، من 1 إلى 3)')), minLines: 2, maxLines: 4),
          const SizedBox(height: 8),
          TextField(controller: _expl, decoration: InputDecoration(labelText: tr('Explanation', 'الشرح'))),
          const SizedBox(height: 8),
          SegmentedButton<int>(segments: [for (final d in [1, 2, 3]) ButtonSegment(value: d, label: Text(tr(['', 'Easy', 'Medium', 'Hard'][d], ['', 'سهل', 'متوسط', 'صعب'][d])))], selected: {_diff}, onSelectionChanged: (s) => setState(() => _diff = s.first)),
          const SizedBox(height: 8),
          FilledButton(onPressed: _add, child: Text(tr('Add question', 'أضف السؤال'))),
        ])),
        Section('${tr('My questions', 'أسئلتي')} (${app.custom.length})', Column(children: [
          for (final q in app.custom) Card(child: ListTile(title: Text(q.text), subtitle: Text('${topicName(q.topic)} · ${q.answer}'), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () { app.custom.remove(q); app.changed(); }))),
        ])),
      ]),
    );
  }

  void _add() {
    final wrong = _wrong.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty && e != _ans.text.trim()).toSet().take(3).toList();
    if (_text.text.trim().isEmpty || _ans.text.trim().isEmpty || wrong.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Fill question, answer and at least one wrong option.', 'اكتب السؤال والإجابة وخياراً خاطئاً واحداً على الأقل.'))));
      return;
    }
    app.addCustomQuestion(Question('c${DateTime.now().microsecondsSinceEpoch}', _topic, _diff, _text.text.trim(), [_ans.text.trim(), ...wrong], _ans.text.trim(), _expl.text.trim().isEmpty ? tr('Added by teacher.', 'أضافه المعلم.') : _expl.text.trim()));
    _text.clear();
    _ans.clear();
    _wrong.clear();
    _expl.clear();
  }
}
