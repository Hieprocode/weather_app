// lib/screens/weather_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:diacritic/diacritic.dart';
import '../models/forecast_model.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  WeatherScreenState createState() => WeatherScreenState();
}

class WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sanitizedCityName = removeDiacritics('Ho Chi Minh').toLowerCase();
      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).fetchWeather(sanitizedCityName);
    });
  }

  void _search() {
    final rawCityName = _controller.text.trim();
    if (rawCityName.isNotEmpty) {
      final sanitizedCityName = removeDiacritics(rawCityName).toLowerCase();
      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).fetchWeather(sanitizedCityName);
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade300, Colors.blue.shade800],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Phần tìm kiếm ---
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _search(),
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: InputDecoration(
                    hintText: 'Nhập tên thành phố...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: _search,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              // --- Phần hiển thị kết quả ---
              Expanded(
                child: Consumer<WeatherProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.weather == null) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    if (provider.errorMessage != null) {
                      return Center(
                        child: Text(
                          provider.errorMessage!,
                          style: const TextStyle(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    if (provider.weather == null) {
                      return const Center(
                        child: Text('Tìm kiếm thành phố để xem thời tiết'),
                      );
                    }

                    // Giao diện chính khi có dữ liệu
                    return Column(
                      children: [
                        // PHẦN THỜI TIẾT HIỆN TẠI
                        Expanded(
                          flex: 3,
                          child: _buildCurrentWeather(provider),
                        ),
                        // PHẦN DỰ BÁO 5 NGÀY
                        Expanded(flex: 2, child: _buildForecastList(provider)),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentWeather(WeatherProvider provider) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          provider.weather!.cityName,
          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Image.network(
          'https://openweathermap.org/img/wn/${provider.weather!.icon}@4x.png',
          width: 150,
          height: 150,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          },
        ),
        Text(
          '${provider.weather!.temperature.toStringAsFixed(0)}°C',
          style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w200),
        ),
        Text(
          toBeginningOfSentenceCase(provider.weather!.description) ?? '',
          style: const TextStyle(fontSize: 22, fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildForecastList(WeatherProvider provider) {
    if (provider.isLoading && provider.forecasts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 20.0, top: 10.0),
          child: Text(
            'Dự báo hàng ngày',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: provider.forecasts.length,
            itemBuilder: (context, index) {
              final forecast = provider.forecasts[index];
              return ForecastCard(forecast: forecast);
            },
          ),
        ),
      ],
    );
  }
}

// TÁCH RA WIDGET RIÊNG CHO TỪNG MỤC DỰ BÁO
class ForecastCard extends StatelessWidget {
  final Forecast forecast;
  const ForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromRGBO(255, 255, 255, 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                // Định dạng ngày: 'Th 2', 'Th 3'...
                DateFormat('E', 'vi_VN').format(forecast.dateTime),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Image.network(
                'https://openweathermap.org/img/wn/${forecast.icon}@2x.png',
              ),
              Text(
                '${forecast.temperature.toStringAsFixed(0)}°C',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
