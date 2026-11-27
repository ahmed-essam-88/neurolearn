import 'package:material_ui/material_ui.dart';
import '../main.dart';
import 'student.dart';
import 'tutor_screen.dart';
import 'teacher.dart';
import 'admin.dart';
import 'progress.dart';

class Shell extends StatefulWidget {
  final String role;
  const Shell._(this.role);
  factory Shell.forRole(String role) => Shell._(role);
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final role = app.profile.role;
        final tabs = <(IconData, String, Widget)>[
          if (role == 'student') ...[
            (Icons.home_rounded, tr('Home', 'الرئيسية'), const StudentHome()),
            (Icons.menu_book_rounded, tr('Learn', 'تعلّم'), const LearnTab()),
            (Icons.replay_circle_filled_rounded, tr('Review', 'مراجعة'), const ReviewTab()),
            (Icons.smart_toy_rounded, tr('Tutor', 'المعلم'), const TutorScreen()),
            (Icons.insights_rounded, tr('Progress', 'تقدمي'), const ProgressTab()),
          ],
          if (role == 'teacher') ...[
            (Icons.groups_rounded, tr('Classes', 'الفصول'), const TeacherClasses()),
            (Icons.quiz_rounded, tr('Questions', 'الأسئلة'), const QuestionBank()),
            (Icons.smart_toy_rounded, tr('Tutor', 'المعلم'), const TutorScreen()),
            (Icons.settings_rounded, tr('Settings', 'الإعدادات'), const ProfileSettings()),
          ],
          if (role == 'admin') ...[
            (Icons.dashboard_rounded, tr('Overview', 'نظرة عامة'), const AdminOverview()),
            (Icons.library_books_rounded, tr('Content', 'المحتوى'), const AdminContent()),
            (Icons.settings_rounded, tr('Settings', 'الإعدادات'), const ProfileSettings()),
          ],
        ];
        final idx = _i.clamp(0, tabs.length - 1);
        return Scaffold(
          body: SafeArea(child: IndexedStack(index: idx, children: tabs.map((t) => t.$3).toList())),
          bottomNavigationBar: NavigationBar(
            selectedIndex: idx,
            onDestinationSelected: (i) => setState(() => _i = i),
            destinations: [for (final t in tabs) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
          ),
        );
      },
    );
  }
}
