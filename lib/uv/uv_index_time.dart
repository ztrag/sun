class UvIndexTime {
  final DateTime dateTime;
  final double uvIndex;
  final int? minutesToBurn;

  const UvIndexTime({
    required this.dateTime,
    required this.uvIndex,
    this.minutesToBurn,
  });

  UvIndexTime copyWith({int? minutesToBurn}) {
    return UvIndexTime(
      dateTime: dateTime,
      uvIndex: uvIndex,
      minutesToBurn: minutesToBurn ?? this.minutesToBurn,
    );
  }

  @override
  String toString() {
    return '$dateTime, $uvIndex, $minutesToBurn';
  }
}
