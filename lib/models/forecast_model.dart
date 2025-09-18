class Forecast {
  final DateTime dateTime;
  final double temperature;
  final String icon;

  Forecast({
    required this.dateTime,
    required this.temperature,
    required this.icon,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: json['main']['temp'].toDouble(),
      icon: json['weather'][0]['icon'],
    );
  }
}
