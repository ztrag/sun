import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_events/solar_events.dart';
import 'package:sun/util/timezone_util.dart';
import 'package:sun/uv/uv_index_time.dart';

class DaylightDetails extends StatelessWidget {
  final ValueListenable<UvIndexTime> current;
  final double latitude;
  final double longitude;

  const DaylightDetails({
    super.key,
    required this.current,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: current,
      builder: (_, value, _) {
        final timezoneOffset = TimezoneUtil().timezoneOffset(
          latitude,
          longitude,
          current.value.dateTime,
        );
        final solarTimes = SunTimes(
          date: current.value.dateTime,
          latitude: latitude,
          longitude: longitude,
          utcOffset: timezoneOffset,
        );
        final p = sunPosition(
          current.value.dateTime,
          latitude: latitude,
          longitude: longitude,
        );
        final textStyle = Theme.of(context).textTheme.titleMedium!
            .copyWith(color: Colors.black);
        return Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _Painter(this)),
                ),
              ),
            ),
            Positioned.fill(
              child: Center(
                child: ValueListenableBuilder(
                  valueListenable: current,
                  builder: (_, value, _) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.watch, color: Colors.black, size: 14),
                          SizedBox(width: 4),
                          Text(
                            DateFormat.Hm().format(current.value.dateTime),
                            style: textStyle,
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.light_mode, color: Colors.black, size: 14),
                          SizedBox(width: 4),
                          Text(
                            '${solarTimes.dayLength.inMinutes ~/ 60}h'
                            ' ${solarTimes.dayLength.inMinutes % 60}m',
                            style: textStyle,
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(
                            p.elevation > 0
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: Colors.black,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '${p.elevation.round()}°',
                            style: textStyle,
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.navigation, color: Colors.black, size: 14),
                          SizedBox(width: 4),
                          Text(
                            '${p.azimuth.round()}°'
                            ' ${_getCardinalDirection(p.azimuth)}',
                            style: textStyle,
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getCardinalDirection(double degrees) {
    const directions = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];

    final normalized = (degrees % 360 + 360) % 360;
    final index = (normalized / 22.5).round() % 16;
    return directions[index];
  }
}

class _Painter extends CustomPainter {
  final DaylightDetails widget;

  _Painter(this.widget);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.yellow;
    final center = Offset(size.width / 2, size.height / 2);
    const n = 6;
    for (var i = n; i >= 0; i--) {
      canvas.drawCircle(
        center,
        size.height * (i + 3) / 6,
        paint
          ..color = Color.lerp(
            Colors.yellow,
            Colors.red,
            i / n,
          )!.withAlpha(255 - i * 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Painter oldDelegate) {
    return oldDelegate.widget != widget;
  }
}
