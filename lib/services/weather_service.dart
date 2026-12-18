import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/weather_info.dart';

class WeatherService {
  Future<WeatherInfo> getCurrentWeather() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) throw Exception('กรุณาเปิดบริการตำแหน่งที่ตั้ง');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('ไม่ได้รับอนุญาตให้เข้าถึงตำแหน่ง');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': position.latitude.toString(),
      'longitude': position.longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,weather_code',
      'timezone': 'auto',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('ไม่สามารถโหลดข้อมูลสภาพอากาศได้ (${response.statusCode})');
    }
    return WeatherInfo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
