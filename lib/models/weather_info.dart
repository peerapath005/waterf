class WeatherInfo {
  final double temperature;
  final int humidity;
  final int weatherCode;
  final String description;

  const WeatherInfo({
    required this.temperature,
    required this.humidity,
    required this.weatherCode,
    required this.description,
  });

  int get suggestedExtraMl {
    if (temperature >= 35) return 400;
    if (temperature >= 30) return 250;
    return 0;
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    final code = (json['current']?['weather_code'] as num?)?.toInt() ?? 0;
    return WeatherInfo(
      temperature: (json['current']?['temperature_2m'] as num?)?.toDouble() ?? 0,
      humidity: (json['current']?['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      weatherCode: code,
      description: describeCode(code),
    );
  }

  static String describeCode(int code) {
    if (code == 0) return 'ท้องฟ้าแจ่มใส';
    if ([1, 2, 3].contains(code)) return 'มีเมฆบางส่วน';
    if ([45, 48].contains(code)) return 'มีหมอก';
    if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code)) return 'ฝนตก';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return 'หิมะ';
    if ([95, 96, 99].contains(code)) return 'พายุฝนฟ้าคะนอง';
    return 'สภาพอากาศทั่วไป';
  }
}
