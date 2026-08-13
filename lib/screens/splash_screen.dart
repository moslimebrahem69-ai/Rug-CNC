import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ambient_audio.dart';
import '../services/machine_service.dart';
import '../theme/hmi_colors.dart';
import 'hmi_shell_screen.dart';

/// Loading screen — centered mark + motion so the user never feels stuck.
class SplashScreen extends StatefulWidget {
  final bool autoBoot;
  const SplashScreen({super.key, this.autoBoot = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  double _progress = 0.08;
  String _phase = 'جاري التحميل…';
  late final AnimationController _breathe;
  late final AnimationController _spin;
  late final AnimationController _fadeIn;

  static const _minSplash = Duration(milliseconds: 4200);
  static const _maxWait = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    _fadeIn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    if (widget.autoBoot) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
    } else {
      _progress = 0.4;
      _phase = 'جاري التحميل…';
    }
  }

  Future<void> _boot() async {
    final svc = context.read<MachineService>();
    final started = DateTime.now();

    await AmbientAudio.instance.start();
    if (!mounted) return;

    setState(() {
      _phase = 'تشغيل خدمات التحكم…';
      _progress = 0.2;
    });

    await svc.start();
    if (!mounted) return;

    setState(() {
      _phase = 'ربط محرك الحركة…';
      _progress = 0.5;
    });

    final deadline = DateTime.now().add(_maxWait);
    while (mounted && DateTime.now().isBefore(deadline)) {
      if (svc.status.connected) break;
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      setState(() {
        _progress = (_progress + 0.035).clamp(0.5, 0.88);
        _phase = 'استقرار النظام… برجاء الانتظار';
      });
    }

    if (!mounted) return;
    setState(() {
      _phase = 'تم التحميل بنجاح';
      _progress = 0.97;
    });

    final elapsed = DateTime.now().difference(started);
    final remain = _minSplash - elapsed;
    if (remain > Duration.zero) await Future<void>.delayed(remain);

    if (!mounted) return;
    setState(() => _progress = 1.0);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HmiShellScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 550),
      ),
    );
  }

  @override
  void dispose() {
    _breathe.dispose();
    _spin.dispose();
    _fadeIn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1018),
      body: FadeTransition(
        opacity: _fadeIn,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Atmospheric dark background
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 1.15,
                  colors: [
                    Color(0xFF1A2740),
                    Color(0xFF0E1522),
                    Color(0xFF070A10),
                  ],
                ),
              ),
            ),
            // soft moving glow behind logo
            AnimatedBuilder(
              animation: _spin,
              builder: (context, _) {
                final a = _spin.value * 2 * math.pi;
                return Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    offset: Offset(math.cos(a) * 12, math.sin(a) * 8 - 36),
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            HmiColors.accent.withValues(alpha: 0.22),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Centered content
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([_breathe, _spin]),
                        builder: (context, child) {
                          final scale = 0.94 + (_breathe.value * 0.08);
                          final bob = math.sin(_spin.value * 2 * math.pi) * 6;
                          return Transform.translate(
                            offset: Offset(0, bob),
                            child: Transform.scale(
                              scale: scale,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          width: 220,
                          height: 220,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F1EA),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: HmiColors.accent.withValues(alpha: 0.35),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/brand/dar_kareem_mark.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'استعينوا بالصبر والصلاة',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: Color(0xFFE8EEF5),
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'RugCNC',
                        style: TextStyle(
                          color: HmiColors.accent.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 36),
                      // Orbiting dots — clear “still loading” signal
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: AnimatedBuilder(
                          animation: _spin,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _OrbitPainter(progress: _spin.value),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFF243044),
                          color: HmiColors.accent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: Text(
                          _phase,
                          key: ValueKey(_phase),
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            color: Color(0xFF9AA8BC),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_progress * 100).round()}%',
                        style: const TextStyle(
                          color: Color(0xFF6A7A90),
                          fontSize: 12,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final double progress;
  _OrbitPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.38;
    final track = Paint()
      ..color = const Color(0xFF2A3A50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, track);

    for (var i = 0; i < 3; i++) {
      final a = (progress + i / 3) * 2 * math.pi;
      final p = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      canvas.drawCircle(
        p,
        4.5 - i * 0.6,
        Paint()..color = HmiColors.accent.withValues(alpha: 1 - i * 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) => old.progress != progress;
}
