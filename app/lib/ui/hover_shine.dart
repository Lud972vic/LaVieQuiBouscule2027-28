/// Effet « shine » au survol, pour les boutons importants.
///
/// Enrobe un bouton (ex. `FilledButton`) pour reproduire l'effet de la
/// page d'accueil : au survol, léger soulèvement (-2 px) + balayage
/// brillant diagonal. L'animation est désactivée si l'utilisateur
/// réduit les animations (voir `appReducesMotion`).
///
/// Utilisé sur les CTA forts : « Se connecter », « Créer mon compte »,
/// « Ouvrir la discussion ». Pour un effet plus simple, préférer
/// [PressableScale] (app_motion.dart).
library;

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Enrobe un bouton pour reproduire l'effet de la page d'accueil :
/// au survol, léger soulèvement (-2 px) + balayage brillant diagonal.
/// L'animation est désactivée si l'utilisateur réduit les animations.
class HoverShine extends StatefulWidget {
  const HoverShine({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.enabled = true,
  });

  final Widget child;
  final double borderRadius;
  final bool enabled;

  @override
  State<HoverShine> createState() => _HoverShineState();
}

class _HoverShineState extends State<HoverShine>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _shine;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (_hovered == value || !widget.enabled) return;
    setState(() => _hovered = value);
    if (value) {
      _shine.forward(from: 0);
    } else {
      _shine.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || appReducesMotion(context)) {
      return widget.child;
    }
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _hovered ? 1 : 0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, -2 * t),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: AnimatedBuilder(
                      animation: _shine,
                      builder: (context, _) => CustomPaint(
                        painter: _ShinePainter(progress: _shine.value),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Bande lumineuse diagonale qui traverse le bouton.
class _ShinePainter extends CustomPainter {
  _ShinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.32);

    // Position horizontale de la bande : de -1.6 à +1.6 fois la largeur.
    final bandX = -size.width * 1.6 + progress * size.width * 3.2;
    const bandWidth = 46.0;
    final rect = Rect.fromLTWH(
      bandX - bandWidth / 2,
      -size.height * 2,
      bandWidth,
      size.height * 4,
    );
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00FFFFFF),
          Color(0x73FFFDF9),
          Color(0x00FFFFFF),
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
