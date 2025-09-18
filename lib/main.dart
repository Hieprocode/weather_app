// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // MỚI: Import để định dạng ngày tháng TV
import 'providers/weather_provider.dart';
import 'screens/weather_screen.dart';
import 'services/weather_service.dart';

void main() async {
  // MỚI: Chuyển thành hàm async
  WidgetsFlutterBinding.ensureInitialized(); // MỚI: Đảm bảo Flutter sẵn sàng
  await initializeDateFormatting(
    'vi_VN',
    null,
  ); // MỚI: Khởi tạo định dạng ngày tháng TV

  const String apiKey = 'fb0eb2527ff86e86e97b7e041435bc41';

  runApp(
    // SỬA: Cấu trúc lại Provider để đơn giản và an toàn hơn
    // 1. Cung cấp WeatherService cho toàn ứng dụng
    Provider<WeatherService>(
      create: (_) => WeatherService(apiKey),
      child:
          // 2. ChangeNotifierProvider sẽ đọc WeatherService ở trên và tạo ra WeatherProvider
          ChangeNotifierProvider<WeatherProvider>(
            create: (context) =>
                WeatherProvider(context.read<WeatherService>()),
            child: const MyApp(),
          ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // MỚI: Thêm theme cho text để đảm bảo chữ màu trắng
        textTheme: Theme.of(
          context,
        ).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),
      home: WeatherScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
