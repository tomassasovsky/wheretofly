import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Marks the selected point with the colour and icon of its answer. The dot at
/// the bottom is the exact point.
class MapPin extends StatelessWidget {
  const MapPin({required this.status, super.key});

  final VerdictStatus? status;

  static const width = 44.0;
  static const height = 58.0;
  static const _dot = 9.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = palette.tone(status?.tone ?? AppTone.neutral);
    const white = Color(0xFFFFFFFF);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 36,
              child: CustomPaint(
                size: const Size(10, 7),
                painter: _PointerPainter(colors.solid),
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.solid,
                shape: BoxShape.circle,
                border: Border.all(color: white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                status?.icon ?? CupertinoIcons.location_solid,
                size: 20,
                color: colors.onSolid,
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  color: colors.solid,
                  shape: BoxShape.circle,
                  border: Border.all(color: white, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => oldDelegate.color != color;
}
