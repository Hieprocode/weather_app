import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/weather_provider.dart';
import 'screens/weather_screen.dart';
import 'services/weather_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);

  const String apiKey = 'fb0eb2527ff86e86e97b7e041435bc41';

  runApp(
    Provider<WeatherService>(
      create: (_) => WeatherService(apiKey),
      child: ChangeNotifierProvider<WeatherProvider>(
        create: (context) => WeatherProvider(context.read<WeatherService>()),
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
        textTheme: Theme.of(
          context,
        ).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),
      home: WeatherScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
