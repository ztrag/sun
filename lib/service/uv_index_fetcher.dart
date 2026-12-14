import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:sun/service/uv_index_time_json.dart';
import 'package:sun/uv/uv_index_time.dart';

Future<List<UvIndexTime>> fetchUvIndices(
  double latitude,
  double longitude,
) async {
  final uri = Uri.https('uvindexapi.com', 'api/v1/forecast', {
    'latitude': '$latitude',
    'longitude': '$longitude',
    'timezone': 'Auto',
    'hourly': 'true',
  });

  final response = await http.get(uri, headers: {'Accept': 'application/json'});
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final today = DateUtils.dateOnly(DateTime.now());
  final indices = (json['hourly'] as List)
      .map((e) => UvIndexTimeJson.fromJson(e))
      .where((e) => !DateUtils.dateOnly(e.dateTime).isBefore(today))
      .toList(growable: false);

  var isPrevZero = true;
  var isNextZero = indices[0].uvIndex == 0;
  final filtered = <UvIndexTime>[];
  for (var i = 0; i < indices.length - 1; i++) {
    final isZero = isNextZero;
    isNextZero = indices[i + 1].uvIndex == 0;
    if (isZero && (isPrevZero && isNextZero)) {
      continue;
    }
    filtered.add(indices[i]);
    isPrevZero = isZero;
  }
  if (!isPrevZero) {
    filtered.add(indices.last);
  }

  return filtered;
}
