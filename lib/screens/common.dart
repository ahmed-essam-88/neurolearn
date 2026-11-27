import 'package:material_ui/material_ui.dart';
import '../data/content.dart';
import '../main.dart';

class MasteryBar extends StatelessWidget {
  final double value;
  final double height;
  const MasteryBar(this.value, {super.key, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final c = value < 0.4 ? Colors.redAccent : (value < 0.7 ? Colors.orange : Colors.green);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(value: value.clamp(0, 1), minHeight: height, color: c, backgroundColor: c.withValues(alpha: 0.15)),
    );
  }
}

class Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const Section(this.title, this.child, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            if (trailing != null) trailing!,
          ]),
          const SizedBox(height: 8),
          child,
        ]),
      );
}

class Pad extends StatelessWidget {
  final Widget child;
  const Pad(this.child, {super.key});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(14), child: child);
}

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = app.profile;
    return Column(children: [
      SwitchListTile(title: Text(tr('Arabic (RTL)', 'العربية (من اليمين لليسار)')), value: p.ar, onChanged: (v) { p.ar = v; app.changed(); }),
      SwitchListTile(title: Text(tr('Dark mode', 'الوضع الداكن')), value: p.dark, onChanged: (v) { p.dark = v; app.changed(); }),
      SwitchListTile(title: Text(tr('Larger text', 'نص أكبر')), value: p.bigText, onChanged: (v) { p.bigText = v; app.changed(); }),
      SwitchListTile(title: Text(tr('High contrast', 'تباين عالٍ')), value: p.highContrast, onChanged: (v) { p.highContrast = v; app.changed(); }),
    ]);
  }
}

Future<void> confirmReset(BuildContext context, VoidCallback after) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr('Delete all data?', 'حذف كل البيانات؟')),
      content: Text(tr('This removes your profile, progress and classes from this device. It cannot be undone.', 'سيحذف ملفك وتقدمك وفصولك من هذا الجهاز ولا يمكن التراجع.')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cancel', 'إلغاء'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Delete', 'حذف'))),
      ],
    ),
  );
  if (ok == true) {
    await app.resetAll();
    after();
  }
}

String topicName(String id) => topicById(id).name(app.ar);
