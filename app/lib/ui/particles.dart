/// Fond animé de particules (points en dérive reliés par de fins traits).
///
/// Utilisé par [AppBackground] (brand.dart) pour donner du relief aux
/// écrans. C'est un `CustomPaint` : le dessin est fait « à la main » dans
/// [_ParticlesPainter], les particules bougent dans [_Particle.step].
///
/// Performance : le nombre de particules (`count`) et la distance de
/// liaison (`maxDistance`) influent sur le coût de calcul (les liens sont
/// testés par paires, donc en O(n²)). Garder `count` raisonnable (~30-50).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_motion.dart';

/// Champ de particules décoratif : points en dérive lente reliés par
/// de fins traits, dans l'esprit de l'effet de la page d'accueil.
/// Respecte la préférence « réduire les animations » du système.
class ParticlesField extends StatefulWidget {
  const ParticlesField({
    super.key,
    this.count = 42,
    this.color = AppColors.ivoryStrong,
    this.maxDistance = 95,
    this.opacity = 0.4,
  });

  final int count;
  final Color color;
  final double maxDistance;
  final double opacity;

  @override
  State<ParticlesField> createState() => _ParticlesFieldState();
}

class _ParticlesFieldState extends State<ParticlesField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _particles = <_Particle>[];
  Size _size = Size.zero;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (appReducesMotion(context)) {
      _controller.value = 0.5;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _seed(Size size) {
    if (_particles.isNotEmpty || size.isEmpty) return;
    final random = math.Random(7);
    _particles.addAll(
      List.generate(widget.count, (_) => _Particle.random(random, size)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = Size(constraints.maxWidth, constraints.maxHeight);
        _seed(_size);
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            // Pas de temps fixe par frame : la dérive reste douce
            // quel que soit le taux de rafraîchissement.
            const dt = 1 / 60;
            for (final p in _particles) {
              p.step(_size, dt);
            }
            return CustomPaint(
              painter: _ParticlesPainter(
                particles: _particles,
                color: widget.color,
                maxDistance: widget.maxDistance,
                opacity: widget.opacity,
              ),
              size: _size,
            );
          },
        );
      },
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
  });

  factory _Particle.random(math.Random random, Size size) {
    // Vitesse lente et direction aléatoire, comme sur la landpage.
    final angle = random.nextDouble() * math.pi * 2;
    final speed = 6 + random.nextDouble() * 10; // px/s
    return _Particle(
      x: random.nextDouble() * size.width,
      y: random.nextDouble() * size.height,
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed,
      radius: 1 + random.nextDouble() * 1.8,
    );
  }

  double x;
  double y;
  double vx;
  double vy;
  final double radius;

  void step(Size size, double dt) {
    x += vx * dt;
    y += vy * dt;
    // Rebond doux sur les bords.
    if (x < -radius) {
      x = -x - radius;
      vx = vx.abs();
    } else if (x > size.width + radius) {
      x = size.width * 2 - x + radius;
      vx = -vx.abs();
    }
    if (y < -radius) {
      y = -y - radius;
      vy = vy.abs();
    } else if (y > size.height + radius) {
      y = size.height * 2 - y + radius;
      vy = -vy.abs();
    }
  }
}

class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter({
    required this.particles,
    required this.color,
    required this.maxDistance,
    required this.opacity,
  });

  final List<_Particle> particles;
  final Color color;
  final double maxDistance;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = color.withValues(alpha: opacity);
    final linkPaint = Paint()
      ..color = color.withValues(alpha: opacity * 0.35)
      ..strokeWidth = 0.7;

    // Liens entre particules proches.
    for (var i = 0; i < particles.length; i++) {
      final a = particles[i];
      for (var j = i + 1; j < particles.length; j++) {
        final b = particles[j];
        final dx = a.x - b.x;
        final dy = a.y - b.y;
        final dist = math.sqrt(dx * dx + dy * dy);
        if (dist < maxDistance) {
          linkPaint.color = color.withValues(
            alpha: opacity * 0.35 * (1 - dist / maxDistance),
          );
          canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), linkPaint);
        }
      }
    }

    // Points.
    for (final p in particles) {
      canvas.drawCircle(Offset(p.x, p.y), p.radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter oldDelegate) => true;
}
