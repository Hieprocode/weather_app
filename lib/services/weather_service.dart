import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:collection/collection.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart'; // SỬA: Thêm import còn thiếu

class WeatherService {
  final String apiKey;
  // SỬA: Đưa baseUrl về dạng chung, không chứa endpoint
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  // SỬA: Bỏ required và gán trực tiếp
  WeatherService(this.apiKey);

  Future<Weather> getWeather(String cityName) async {
    // SỬA: Chỉ định rõ endpoint là /weather
    final Uri uri = Uri.parse(
      '$_baseUrl/weather?q=$cityName&appid=$apiKey&units=metric&lang=vi',
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      // Ném ra lỗi chi tiết hơn
      final errorBody = jsonDecode(response.body);
      throw Exception('Không tìm thấy thành phố: ${errorBody['message']}');
    }
  }

  Future<List<Forecast>> getFiveDayForecast(String cityName) async {
    // SỬA: Chỉ định rõ endpoint là /forecast
    final forecastUri = Uri.parse(
      '$_baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric',
    );

    final response = await http.get(forecastUri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> forecastListJson = data['list'];

      final allForecasts = forecastListJson
          .map((json) => Forecast.fromJson(json))
          .toList();

      final forecastsByDay = groupBy(
        allForecasts,
        (Forecast forecast) => forecast.dateTime.day,
      );

      final dailyForecasts = forecastsByDay.values
          .map(
            (dayForecasts) => dayForecasts.firstWhere(
              (forecast) => forecast.dateTime.hour == 12,
              orElse: () => dayForecasts.first,
            ),
          )
          .toList();

      // Giới hạn chỉ lấy 5 ngày tới, bỏ qua ngày hôm nay nếu có
      return dailyForecasts.length > 5
          ? dailyForecasts.sublist(1, 6)
          : dailyForecasts;
    } else {
      throw Exception('Không thể tải dữ liệu dự báo.');
    }
  }
}
