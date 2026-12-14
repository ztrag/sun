import 'package:sun/uv/uv_index_time.dart';

extension UvIndexTimeJson on UvIndexTime {
  static UvIndexTime fromJson(Map<String, dynamic> json) {
    return UvIndexTime(
      dateTime: DateTime.parse('${json['date']} ${json['time']}'),
      uvIndex: (json['uv_index'] as num).toDouble(),
    );
  }
}
