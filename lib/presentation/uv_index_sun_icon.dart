import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/uv_index_time_presentation.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndexSunIcon extends StatelessWidget {
  final UvIndexTime data;

  const UvIndexSunIcon({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: CustomPaint(painter: _Painter(this)),
    );
  }
}

class _Painter extends CustomPainter {
  final UvIndexSunIcon widget;

  _Painter(this.widget);

  @override
  bool shouldRepaint(covariant _Painter oldDelegate) {
    return widget.data != oldDelegate.widget.data;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final r = 12.0;
    final offset = Offset(size.width / 2, size.height / 2);

    final color = widget.data.color;
    paint.color = color.withAlpha(100);
    canvas.drawCircle(offset, r * 1.5, paint);
    paint.color = color.withAlpha(150);
    canvas.drawCircle(offset, r * 1.1, paint);
    paint.color = color;
    canvas.drawCircle(offset, r * 0.7, paint);
  }
}
