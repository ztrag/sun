import 'package:sun/skin/fitzpatrick_skin.dart';
import 'package:sun/uv/uv_index_time.dart';

double maxSunExposureMinutes(int skinTypeIndex, double uvIndex) {
  return kSkinBaseBurnTimeMinutes *
      kFitzpatrickSkinMultipliers[skinTypeIndex] /
      uvIndex;
}

List<double> accumulatedSunDamage(int skinTypeIndex, List<UvIndexTime> data) {
  var damage = 0.0;
  var windowIndex = -1;
  final accumulated = List.filled(
    (data.last.dateTime.difference(data.first.dateTime)).inMinutes,
    0.0,
  );

  final t0 = data.first.dateTime.millisecondsSinceEpoch ~/ 60000;
  for (var i = 0; i < accumulated.length; i++) {
    final t = t0 + i;
    for (; windowIndex < data.length - 1; windowIndex++) {
      if (t <= data[windowIndex + 1].dateTime.millisecondsSinceEpoch ~/ 60000) {
        break;
      }
    }
    double interpolated;
    if (windowIndex == -1) {
      interpolated = data.first.uvIndex;
    } else if (windowIndex == data.length - 1) {
      interpolated = data.last.uvIndex;
    } else {
      final w0 = data[windowIndex].dateTime.millisecondsSinceEpoch ~/ 60000;
      final w1 = data[windowIndex + 1].dateTime.millisecondsSinceEpoch ~/ 60000;
      final t1 = (w1 - t) / (w1 - w0);
      final t2 = 1.0 - t1;
      interpolated =
          t1 * data[windowIndex].uvIndex + t2 * data[windowIndex + 1].uvIndex;
    }

    damage += 1.0 / maxSunExposureMinutes(skinTypeIndex, interpolated);
    accumulated[i] = damage;
  }

  return accumulated;
}

List<int> estimatedMinutesBeforeDamage(
  int skinTypeIndex,
  List<UvIndexTime> data,
) {
  final accumulatedDamage = accumulatedSunDamage(skinTypeIndex, data);
  var end = 0;
  final minutes = List.filled(accumulatedDamage.length, 0);
  for (var i = 0; i < minutes.length; i++) {
    final damageStart = accumulatedDamage[i];
    var damageEnd = end == minutes.length
        ? damageStart
        : accumulatedDamage[end];
    for (; end < minutes.length; end++) {
      damageEnd = accumulatedDamage[end];
      if (damageEnd - damageStart >= 1) {
        break;
      }
    }
    if (damageEnd - damageStart >= 1) {
      minutes[i] = end - i;
    } else {
      // Fill tail
      final damage = damageEnd - damageStart;
      final missing = 1 - damage;
      final last = (maxSunExposureMinutes(
        skinTypeIndex,
        data.last.uvIndex,
      )).clamp(0, 60 * 24);
      minutes[i] = end - i + (last * missing).round();
    }
  }
  return minutes;
}

void main() {
  var i = 0;
  var dateTime = DateTime.now();
  print(
    estimatedMinutesBeforeDamage(2, [
      UvIndexTime(dateTime: DateTime(2026, 12, 10, 19), uvIndex: 0.0),
      UvIndexTime(dateTime: DateTime(2026, 12, 10, 20), uvIndex: 8.0),
      UvIndexTime(dateTime: DateTime(2026, 12, 10, 21), uvIndex: 1.0),
      UvIndexTime(dateTime: DateTime(2026, 12, 10, 22), uvIndex: 3.0),
      UvIndexTime(dateTime: DateTime(2026, 12, 10, 23), uvIndex: 0.0),
    ]).map((e) => '${dateTime.add(Duration(minutes: ++i))} $e').join('\n'),
  );
  print(maxSunExposureMinutes(2, 7.0));
}
