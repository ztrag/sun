import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:solar_events/solar_events.dart';
import 'package:sun/util/hovering_item.dart';
import 'package:sun/util/interpolate_uv_index.dart';
import 'package:sun/util/timezone_util.dart';
import 'package:sun/uv/uv_index_time.dart';

class DaylightPlot extends StatelessWidget {
  final List<UvIndexTime> uvIndices;
  final HoveringItem<UvIndexTime> current;
  final double latitude;
  final double longitude;

  const DaylightPlot({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.uvIndices,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Listener(
        onPointerMove: (move) {
          _onHoverUvIndex(move.localPosition, constraints.maxWidth);
        },
        onPointerUp: (hover) {
          current.onHoverExit();
        },
        child: MouseRegion(
          onHover: (hover) {
            _onHoverUvIndex(hover.localPosition, constraints.maxWidth);
          },
          onExit: (exit) {
            current.onHoverExit();
          },
          child: CustomPaint(painter: _Painter(this)),
        ),
      ),
    );
  }

  void _onHoverUvIndex(Offset offset, double width) {
    final dateTime = DateUtils.dateOnly(DateTime.now())
        .add(Duration(seconds: (offset.dx / width * 60 * 60 * 24).round()));
    current.onHover(interpolateUvIndex(dateTime, uvIndices));
  }
}

class _Painter extends CustomPainter {
  final DaylightPlot widget;

  _Painter(this.widget) : super(repaint: widget.current);

  @override
  void paint(Canvas canvas, Size size) {
    final today = DateUtils.dateOnly(DateTime.now());
    final timezoneOffset = TimezoneUtil().timezoneOffset(
      widget.latitude,
      widget.longitude,
      today,
    );
    final sunTimes = SunTimes(
      date: today,
      latitude: widget.latitude,
      longitude: widget.longitude,
      utcOffset: timezoneOffset,
    );

    _drawTwilightZones(canvas, size, sunTimes);
    _drawElevationPlot(canvas, size, today);
    _drawCurrentPosition(canvas, size);
    _drawSunriseSunsetTexts(canvas, size, sunTimes);
  }

  void _drawTwilightZones(Canvas canvas, Size size, SunTimes sunTimes) {
    final paint = Paint();
    final astronomicalColor = Color.lerp(Colors.blue, Colors.black, 0.8)!;
    final nauticalColor = Color.lerp(Colors.blue, Colors.black, 0.7)!;
    final civilColor = Color.lerp(Colors.blue, Colors.black, 0.6)!;
    final daylightColor = Color.lerp(Colors.blue, Colors.black, 0.5)!;

    _drawTwilightZone(
      canvas,
      size,
      sunTimes.astronomicalDawn.time!,
      sunTimes.nauticalDawn.time!,
      paint..color = astronomicalColor,
      size.height / 2 * 0.1,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.nauticalDawn.time!,
      sunTimes.civilDawn.time!,
      paint..color = nauticalColor,
      size.height / 2 * 0.4,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.civilDawn.time!,
      sunTimes.sunrise.time!,
      paint..color = civilColor,
      size.height / 2 * 0.7,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.sunrise.time!,
      sunTimes.sunset.time!,
      paint..color = daylightColor,
      size.height / 2,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.sunset.time!,
      sunTimes.civilDusk.time!,
      paint..color = civilColor,
      size.height / 2 * 0.7,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.civilDusk.time!,
      sunTimes.nauticalDusk.time!,
      paint..color = nauticalColor,
      size.height / 2 * 0.4,
    );
    _drawTwilightZone(
      canvas,
      size,
      sunTimes.nauticalDusk.time!,
      sunTimes.astronomicalDusk.time!,
      paint..color = astronomicalColor,
      size.height / 2 * 0.1,
    );
  }

  void _drawTwilightZone(
    Canvas canvas,
    Size size,
    DateTime? start,
    DateTime? end,
    Paint paint,
    double padding,
  ) {
    if (start == null || end == null) {
      return;
    }

    final t1 = start.toLocal();
    final t2 = end.toLocal();
    final x1 = (t1.hour * 60 + t1.minute) * size.width / (60 * 24);
    final x2 = (t2.hour * 60 + t2.minute) * size.width / (60 * 24);
    canvas.drawRect(
      Rect.fromLTWH(x1, 0, x2 - x1, size.height - padding),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _Painter oldDelegate) {
    return widget != oldDelegate.widget;
  }

  void _drawElevationPlot(Canvas canvas, Size size, DateTime today) {
    final axisPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axisPaint,
    );

    final path = Path();
    final pathPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (var i = 0; i < size.width; i++) {
      final time = today.add(
        Duration(seconds: (60 * 60 * 24 * i / size.width).round()),
      );
      final p = sunPosition(
        time,
        latitude: widget.latitude,
        longitude: widget.longitude,
      );
      final x = i.toDouble();
      final y = (90.0 - p.elevation) / 180.0 * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      // TODO if UV index color changes, draw current path...
    }
    canvas.drawPath(path, pathPaint);
  }

  void _drawCurrentPosition(Canvas canvas, Size size) {
    final time = widget.current.value.dateTime;
    final p = sunPosition(
      time,
      latitude: widget.latitude,
      longitude: widget.longitude,
    );
    final paint = Paint();
    final offset = Offset(
      (time.hour * 60 + time.minute) * size.width / (24 * 60),
      (90 - p.elevation) / 180.0 * size.height,
    );

    canvas.drawCircle(offset, 10, paint..color = Colors.yellow.withAlpha(50));
    canvas.drawCircle(offset, 7.5, paint..color = Colors.yellow.withAlpha(120));
    canvas.drawCircle(offset, 5, paint..color = Colors.yellow);
    canvas.drawCircle(offset, 2.5, paint..color = Colors.white);
  }

  void _drawSunriseSunsetTexts(Canvas canvas, Size size, SunTimes sunTimes) {
    final t1 = sunTimes.sunrise.time?.toLocal();
    final t2 = sunTimes.sunset.time?.toLocal();
    if (t1 == null || t2 == null) {
      return;
    }
    final x1 = (t1.hour * 60 + t1.minute) * size.width / (60 * 24);
    final x2 = (t2.hour * 60 + t2.minute) * size.width / (60 * 24);

    final sunrisePainter = TextPainter(
      text: TextSpan(
        text: intl.DateFormat.Hm().format(t1),
        style: TextStyle(color: Colors.white, fontSize: 10.0),
      ),
      textDirection: TextDirection.ltr,
    );
    sunrisePainter.layout(minWidth: 0, maxWidth: size.width);
    sunrisePainter.paint(canvas, Offset(x1, size.height / 2 + 2));

    final sunsetPainter = TextPainter(
      text: TextSpan(
        text: intl.DateFormat.Hm().format(t2),
        style: TextStyle(color: Colors.white, fontSize: 10.0),
      ),
      textDirection: TextDirection.ltr,
    );
    sunsetPainter.layout(minWidth: 0, maxWidth: size.width);
    sunsetPainter.paint(
      canvas,
      Offset(x2 - sunsetPainter.size.width, size.height / 2 + 2),
    );
  }
}
