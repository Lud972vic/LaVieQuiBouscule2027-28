import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Icône « vivante » : au survol elle zoome légèrement et pivote un peu,
/// à l'appui elle se comprime. Reproduit l'esprit des micro-interactions
/// de la page d'accueil. Sans effet si « réduire les animations » est actif.
///
/// Usage : `LivelyIcon(icon: Icons.forum_outlined)` à la place de `Icon(...)`
/// dans les boutons et éléments cliquables.
class LivelyIcon extends StatefulWidget {
  const LivelyIcon({
    super.key,
    required this.icon,
    this.size = 24,
    this.color,
    this.hoverScale = 1.14,
    this.hoverRotation = 0.09,
    this.pressScale = 0.88,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final double hoverScale;
  final double hoverRotation;
  final double pressScale;

  @override
  State<LivelyIcon> createState() => _LivelyIconState();
}

class _LivelyIconState extends State<LivelyIcon> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = appReducesMotion(context);
    final hovered = !reduce && _hovered;
    final scale = _pressed && !reduce
        ? widget.pressScale
        : (hovered ? widget.hoverScale : 1.0);
    final rotation = hovered ? widget.hoverRotation : 0.0;

    return MouseRegion(
      onEnter: reduce ? null : (_) => setState(() => _hovered = true),
      onExit: reduce ? null : (_) => setState(() => _hovered = false),
      // ⚠️ `Listener` et non `GestureDetector` : un GestureDetector entre dans
      // l'arène de gestes et gagne le tap face au bouton parent (IconButton,
      // NavigationDestination…), qui devenait alors inerte. Les événements
      // « pointer » ne participent pas à l'arène : le parent reçoit son tap
      // normalement et l'icône garde son feedback visuel à l'appui.
      child: Listener(
        behavior: HitTestBehavior.deferToChild,
        onPointerDown: reduce ? null : (_) => setState(() => _pressed = true),
        onPointerUp: reduce ? null : (_) => setState(() => _pressed = false),
        onPointerCancel: reduce ? null : (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: scale,
          duration: appMotion(
            context,
            const Duration(milliseconds: 160),
          ),
          curve: Curves.easeOutBack,
          child: AnimatedRotation(
            turns: rotation,
            duration: appMotion(
              context,
              const Duration(milliseconds: 200),
            ),
            curve: Curves.easeOutBack,
            child: Icon(widget.icon, size: widget.size, color: widget.color),
          ),
        ),
      ),
    );
  }
}
