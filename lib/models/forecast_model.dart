// lib/models/forecast_model.dart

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
      // API trả về timestamp (dt), chúng ta nhân 1000 để chuyển sang milliseconds
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: json['main']['temp'].toDouble(),
      icon: json['weather'][0]['icon'],
    );
  }
}
