import 'package:material_ui/material_ui.dart';

/// Tactile 3D sculpted calculator key with beveled depth, top specular sheen,
/// ambient drop shadow, and physical press-down travel.
class CalcButton extends StatefulWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.onTap,
    this.icon,
    this.iconSize = 22,
    this.glowColor,
    this.isHighlighted = false,
    this.fontSize = 24,
    this.fontWeight = FontWeight.w500,
    this.flex = 1,
    this.borderRadius = 26.0,
    this.cellPadding = const EdgeInsets.all(4.5),
    this.depth = 5.0,
    this.tooltip,
  });

  final String label;
  final IconData? icon;
  final double iconSize;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onTap;
  final Color? glowColor;
  final bool isHighlighted;
  final double fontSize;
  final FontWeight fontWeight;
  final int flex;
  final double borderRadius;
  final EdgeInsetsGeometry cellPadding;
  final double depth;
  final String? tooltip;

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.isHighlighted
        ? Color.alphaBlend(
            Colors.white.withValues(alpha: 0.22),
            widget.backgroundColor,
          )
        : widget.backgroundColor;

    // 3D face gradient colors: bright top rim -> rich core -> shaded bottom
    final topFace = Color.lerp(baseColor, Colors.white, 0.19) ?? baseColor;
    final midFace = baseColor;
    final bottomFace = Color.lerp(baseColor, Colors.black, 0.28) ?? baseColor;

    // Darker extruded base lip under the key to create physical 3D thickness
    final baseLipColor = Color.lerp(baseColor, Colors.black, 0.62) ?? Colors.black;

    final topBorder = widget.isHighlighted
        ? Colors.white.withValues(alpha: 0.85)
        : Color.lerp(widget.borderColor, Colors.white, 0.35) ??
            widget.borderColor;

    final radius = widget.borderRadius;
    final restTravel = widget.depth;
    final pressedTravel = (restTravel * 0.3).clamp(1.0, 2.0);
    final travel = _pressed ? pressedTravel : restTravel;

    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 85),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        top: _pressed ? (restTravel - pressedTravel) : 0.0,
        bottom: travel,
      ),
      decoration: BoxDecoration(
        color: baseLipColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (widget.glowColor != null)
            BoxShadow(
              color: widget.glowColor!.withValues(alpha: _pressed ? 0.35 : 0.6),
              blurRadius: _pressed ? 10 : 18,
              spreadRadius: _pressed ? 0 : 1.5,
              offset: Offset(0, _pressed ? 2 : 5),
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: _pressed ? 0.3 : 0.55),
              blurRadius: _pressed ? 4 : 10,
              offset: Offset(0, _pressed ? 2 : 5),
            ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 1),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.45, 1.0],
            colors: [topFace, midFace, bottomFace],
          ),
          border: Border.all(
            color: topBorder,
            width: widget.isHighlighted ? 1.6 : 1.15,
          ),
        ),
        child: Stack(
          children: [
            // Subtle top glossy rim highlight for 3D glass/ceramic curvature
            Positioned(
              top: 1.5,
              left: 8,
              right: 8,
              height: radius > 20 ? 12 : 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: _pressed ? 0.14 : 0.26),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: widget.icon != null
                  ? Icon(
                      widget.icon,
                      size: widget.iconSize,
                      color: widget.textColor,
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          widget.label,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: widget.fontSize,
                            fontWeight: widget.fontWeight,
                            letterSpacing: 0.2,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(
                                  alpha: widget.glowColor != null ? 0.22 : 0.55,
                                ),
                                offset: const Offset(0, 1.5),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }

    return Expanded(
      flex: widget.flex,
      child: Padding(
        padding: widget.cellPadding,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: content,
        ),
      ),
    );
  }
}
