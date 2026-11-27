import 'package:material_ui/material_ui.dart';
import '../engine/engine.dart';
import '../main.dart';

class TutorScreen extends StatefulWidget {
  const TutorScreen({super.key});
  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  final _ctl = TextEditingController();
  final _scroll = ScrollController();
  final List<(bool, String)> _msgs = [];
  String _style = 'steps';

  void _send([String? text]) {
    final t = (text ?? _ctl.text).trim();
    if (t.isEmpty) return;
    setState(() {
      _msgs.add((true, t));
      _msgs.add((false, Tutor.reply(t, _style, app.ar, app.stats)));
      _ctl.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final styles = {
      'simple': tr('Simple', 'بسيط'),
      'detailed': tr('Detailed', 'مفصل'),
      'example': tr('Example', 'مثال'),
      'steps': tr('Step-by-step', 'خطوة بخطوة'),
      'practice': tr('Practice', 'تدريب'),
    };
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, children: [
          Text(tr('Tutor', 'المعلم'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          Chip(label: Text(tr('Rule-based, no cloud AI', 'قائم على قواعد، بدون ذكاء سحابي'), style: const TextStyle(fontSize: 11))),
        ]),
      ),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          for (final e in styles.entries) Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(e.value), selected: _style == e.key, onSelected: (_) => setState(() => _style = e.key))),
        ]),
      ),
      Expanded(
        child: _msgs.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('Try: 2x+5=17    (12+8)*3    explain fractions    what are loops', 'جرّب: 2x+5=17    (12+8)*3    اشرح الكسور    ما هي الحلقات'), textAlign: TextAlign.center)))
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                itemCount: _msgs.length,
                itemBuilder: (_, i) {
                  final m = _msgs[i];
                  return Align(
                    alignment: m.$1 ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                      decoration: BoxDecoration(color: m.$1 ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
                      child: SelectableText(m.$2),
                    ),
                  );
                },
              ),
      ),
      Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          Expanded(child: TextField(controller: _ctl, onSubmitted: _send, decoration: InputDecoration(hintText: tr('Ask or type a problem', 'اسأل أو اكتب مسألة')))),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
        ]),
      ),
    ]);
  }
}
