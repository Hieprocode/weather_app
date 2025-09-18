// lib/providers/weather_provider.dart

import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../models/forecast_model.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService;

  WeatherProvider(this._weatherService);

  Weather? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  // Cung cấp các getter để UI có thể truy cập
  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Forecast> _forecasts = [];
  List<Forecast> get forecasts => _forecasts;
  Future<void> fetchWeather(String sanitizedCityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Lấy dữ liệu thời tiết hiện tại (như cũ)
      _weather = await _weatherService.getWeather(sanitizedCityName);

      // MỚI: Lấy luôn dữ liệu dự báo 5 ngày
      _forecasts = await _weatherService.getFiveDayForecast(sanitizedCityName);
    } catch (e) {
      _errorMessage = e.toString();
      // Xóa dữ liệu cũ nếu có lỗi
      _weather = null;
      _forecasts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
