import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../main.dart';
import 'onboarding.dart';
import 'shell.dart';

class LogoPainter extends CustomPainter {
  final double t; // 0..1 animation
  LogoPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final nodes = <Offset>[
      c + Offset(-r * .55, -r * .25),
      c + Offset(-r * .15, -r * .6),
      c + Offset(r * .35, -r * .45),
      c + Offset(r * .6, 0),
      c + Offset(r * .25, r * .5),
      c + Offset(-r * .3, r * .45),
      c + Offset(-r * .6, r * .15),
      c,
    ];
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.7 * t)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < nodes.length - 1; i++) {
      final p = Path()..moveTo(nodes[i].dx, nodes[i].dy);
      final end = Offset.lerp(nodes[i], nodes[i + 1], t)!;
      p.lineTo(end.dx, end.dy);
      canvas.drawPath(p, line);
    }
    for (final i in [0, 2, 3, 5, 6]) {
      canvas.drawLine(nodes[i], Offset.lerp(nodes[i], nodes[7], t)!, line);
    }
    for (var i = 0; i < nodes.length; i++) {
      final pulse = 1 + 0.15 * sin(t * pi * 2 + i);
      canvas.drawCircle(nodes[i], (i == 7 ? r * .13 : r * .08) * t * pulse, Paint()..color = i == 7 ? const Color(0xFFFFD166) : Colors.white);
    }
  }

  @override
  bool shouldRepaint(LogoPainter o) => o.t != t;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2300), () {
      if (!mounted) return;
      final p = app.profile;
      final Widget next = !p.onboarded ? const OnboardingScreen() : Shell.forRole(p.role);
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF3B1FA8), Color(0xFF6C4BE8), Color(0xFF2B88D8)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 150, height: 150, child: CustomPaint(painter: LogoPainter(Curves.easeOutCubic.transform(_c.value)))),
              const SizedBox(height: 24),
              Opacity(
                opacity: _c.value,
                child: const Text('NEUROLEARN', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 4)),
              ),
              const SizedBox(height: 6),
              Opacity(opacity: _c.value, child: Text(tr('Learning that adapts to you', 'تعلّم يتكيّف معك'), style: const TextStyle(color: Colors.white70))),
            ]),
          ),
        ),
      ),
    );
  }
}
