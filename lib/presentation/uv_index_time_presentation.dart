import 'package:material_ui/material_ui.dart';
import 'package:sun/uv/uv_index_time.dart';

extension UvIndexTimePresentation on UvIndexTime {
  Color get color {
    if (uvIndex == 0) {
      return Colors.blue;
    } else if (uvIndex <= 2) {
      return Colors.green;
    } else if (uvIndex <= 3) {
      return Color.lerp(Colors.green, Colors.yellow, uvIndex - 2)!;
    } else if (uvIndex <= 5) {
      return Colors.yellow;
    } else if (uvIndex <= 6) {
      return Color.lerp(Colors.yellow, Colors.orange, uvIndex - 5)!;
    } else if (uvIndex <= 7) {
      return Colors.orange;
    } else if (uvIndex <= 8) {
      return Color.lerp(Colors.orange, Colors.red, uvIndex - 7)!;
    } else if (uvIndex <= 10) {
      return Colors.red;
    } else if (uvIndex <= 11) {
      return Color.lerp(Colors.red, Colors.purpleAccent, uvIndex - 10)!;
    } else {
      return Colors.purpleAccent;
    }
  }

  String get risk {
    if (uvIndex == 0) {
      return 'None';
    } else if (uvIndex <= 2) {
      return 'Low';
    } else if (uvIndex <= 5) {
      return 'Moderate';
    } else if (uvIndex <= 7) {
      return 'High';
    } else if (uvIndex <= 10) {
      return 'Very High';
    } else {
      return 'Extreme';
    }
  }

  String get minutesToBurnString {
    final minutes = (minutesToBurn ?? 999999).clamp(0, 60 * 10);
    return minutes >= 600
        ? '-'
        : minutes >= 60
        ? '${minutes ~/ 60}h ${minutes % 60}m'
        : '${minutes}m';
  }
}
