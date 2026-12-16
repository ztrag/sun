import 'package:sun/uv/uv_index_time.dart';

UvIndexTime interpolateUvIndex(DateTime dateTime, List<UvIndexTime> uvIndices) {
  if (dateTime.isBefore(uvIndices.first.dateTime)) {
    return uvIndices.first.copyWith(dateTime: dateTime);
  } else if (dateTime.isAfter(uvIndices.last.dateTime)) {
    return uvIndices.last.copyWith(dateTime: dateTime);
  }

  for (var i = 1; i < uvIndices.length; i++) {
    if (!dateTime.isAfter(uvIndices[i].dateTime)) {
      final a = uvIndices[i - 1];
      final b = uvIndices[i];
      final w =
          (dateTime.millisecondsSinceEpoch -
              a.dateTime.millisecondsSinceEpoch) /
          (b.dateTime.millisecondsSinceEpoch -
              a.dateTime.millisecondsSinceEpoch);
      return UvIndexTime(
        dateTime: dateTime,
        uvIndex: a.uvIndex * (1 - w) + b.uvIndex * w,
        minutesToBurn: (a.minutesToBurn! * (1 - w) + b.minutesToBurn! * w)
            .round(),
      );
    }
  }
  return uvIndices[1];
}
