import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'auth.dart';
import 'store.dart';
import 'screens/splash.dart';

final app = AppState();
final auth = AuthService();

String tr(String en, String ar) => app.ar ? ar : en;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  await auth.load();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(const NeuroLearnApp());
}

class NeuroLearnApp extends StatelessWidget {
  const NeuroLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final p = app.profile;
        final seed = const Color(0xFF5B3FD9);
        ThemeData theme(Brightness b) {
          var cs = ColorScheme.fromSeed(seedColor: seed, brightness: b);
          if (p.highContrast) {
            cs = b == Brightness.dark
                ? const ColorScheme.dark(primary: Colors.yellow, onPrimary: Colors.black, surface: Colors.black, onSurface: Colors.white)
                : const ColorScheme.light(primary: Color(0xFF1A0DAB), onPrimary: Colors.white, surface: Colors.white, onSurface: Colors.black);
          }
          return ThemeData(
            colorScheme: cs,
            useMaterial3: true,
            fontFamily: null,
            cardTheme: CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: cs.outlineVariant)), margin: EdgeInsets.zero),
            filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
            inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
          );
        }

        return MaterialApp(
          title: 'NEUROLEARN',
          debugShowCheckedModeBanner: false,
          theme: theme(Brightness.light),
          darkTheme: theme(Brightness.dark),
          themeMode: p.dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => Directionality(
            textDirection: p.ar ? TextDirection.rtl : TextDirection.ltr,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(p.bigText ? 1.25 : 1.0)),
              child: child!,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
