import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _indexController = TextEditingController(
    text: '224208A',
  );

  double? latitude;
  double? longitude;
  String? requestUrl;

  bool isLoading = false;
  bool isCached = false;
  String? errorMessage;

  double? temperature;
  double? windSpeed;
  int? weatherCode;
  String? lastUpdate;

  @override
  void initState() {
    super.initState();
    _loadCachedData();
  }

  void _calculateCoordinates() {
    final index = _indexController.text.trim();
    if (index.length < 4) {
      setState(() {
        errorMessage = 'Index must be at least 4 digits';
      });
      return;
    }

    final firstTwo = int.parse(index.substring(0, 2));
    final nextTwo = int.parse(index.substring(2, 4));

    final lat = 5 + (firstTwo / 10.0);
    final lon = 79 + (nextTwo / 10.0);

    setState(() {
      latitude = lat;
      longitude = lon;
      requestUrl =
          'https://api.open-meteo.com/v1/forecast?'
          'latitude=${lat.toStringAsFixed(2)}&'
          'longitude=${lon.toStringAsFixed(2)}&'
          'current_weather=true';
      errorMessage = null;
    });
  }

  Future<void> _fetchWeather() async {
    if (latitude == null || longitude == null) {
      _calculateCoordinates();
      if (latitude == null || longitude == null) return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      isCached = false;
    });

    try {
      final response = await http
          .get(Uri.parse(requestUrl!))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final currentWeather = data['current_weather'];

        setState(() {
          temperature = currentWeather['temperature'].toDouble();
          windSpeed = currentWeather['windspeed'].toDouble();
          weatherCode = currentWeather['weathercode'];
          lastUpdate = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
          isLoading = false;
          isCached = false;
        });

        await _cacheData();
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      await _loadCachedData();

      setState(() {
        isLoading = false;
        if (temperature != null) {
          errorMessage = 'You appear to be offline. Showing cached data.';
          isCached = true;
        } else {
          errorMessage = 'You are offline and no cached data is available.';
        }
      });
    }
  }

  Future<void> _cacheData() async {
    final prefs = await SharedPreferences.getInstance();
    if (temperature != null) await prefs.setDouble('temperature', temperature!);
    if (windSpeed != null) await prefs.setDouble('windSpeed', windSpeed!);
    if (weatherCode != null) await prefs.setInt('weatherCode', weatherCode!);
    if (lastUpdate != null) await prefs.setString('lastUpdate', lastUpdate!);
    if (requestUrl != null) await prefs.setString('requestUrl', requestUrl!);
  }

  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedTemp = prefs.getDouble('temperature');

    if (cachedTemp != null) {
      setState(() {
        temperature = cachedTemp;
        windSpeed = prefs.getDouble('windSpeed');
        weatherCode = prefs.getInt('weatherCode');
        lastUpdate = prefs.getString('lastUpdate');
        requestUrl = prefs.getString('requestUrl');
        isCached = true;
      });
    }
  }

  Future<bool> _shouldShowWeatherTips() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('showWeatherTips') ?? true;
  }

  String _getWeatherDescription(int? code) {
    if (code == null) return 'Unknown';
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  String _getWeatherTip(int? code, double? temp) {
    if (code == null || temp == null) return '';

    if (code == 0) {
      return temp > 30
          ? '☀️ Very hot! Stay hydrated and wear sunscreen.'
          : '☀️ Perfect weather! Enjoy the sunshine.';
    }
    if (code <= 3) return '⛅ Partly cloudy. Great day to be outside!';
    if (code <= 48) return '🌫️ Foggy conditions. Drive carefully!';
    if (code <= 67) return '🌧️ Rain expected. Don\'t forget your umbrella!';
    if (code <= 77) return '❄️ Snow forecast. Dress warmly and drive safely.';
    if (code <= 82) return '🌦️ Rain showers likely. Keep an umbrella handy.';
    if (code <= 86) return '🌨️ Snow showers expected. Stay warm!';
    if (code <= 99) return '⛈️ Thunderstorm warning! Stay indoors if possible.';

    return '🌤️ Check the weather regularly for updates.';
  }

  IconData _getWeatherIcon(int? code) {
    if (code == null) return Icons.help_outline;
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.wb_cloudy;
    if (code <= 48) return Icons.foggy;
    if (code <= 67) return Icons.water_drop;
    if (code <= 77) return Icons.ac_unit;
    if (code <= 82) return Icons.umbrella;
    if (code <= 86) return Icons.snowing;
    if (code <= 99) return Icons.thunderstorm;
    return Icons.help_outline;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchWeather,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Index',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _indexController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Index',
                        hintText: 'e.g., 224208A',
                      ),
                      keyboardType: TextInputType.text,
                      onChanged: (_) => _calculateCoordinates(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (latitude != null && longitude != null)
              Card(
                elevation: 4,
                color: Colors.deepPurple.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Computed Coordinates',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Latitude',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  '${latitude?.toStringAsFixed(2) ?? '0.00'}°',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Longitude',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  '${longitude?.toStringAsFixed(2) ?? '0.00'}°',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: isLoading ? null : _fetchWeather,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.cloud_download),
              label: Text(isLoading ? 'Fetching...' : 'Fetch Weather'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            if (errorMessage != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (temperature != null) ...[
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.deepPurple.shade400,
                        Colors.deepPurple.shade700,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (isCached)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cached, color: Colors.white, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'Cached Data',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        '${temperature?.toStringAsFixed(1) ?? '0.0'}°C',
                        style: const TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _getWeatherDescription(weatherCode),
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildWeatherInfo(
                            Icons.air,
                            '${windSpeed?.toStringAsFixed(1) ?? '0.0'} km/h',
                            'Wind',
                          ),
                          _buildWeatherInfo(
                            Icons.water_drop,
                            '${weatherCode ?? 0}',
                            'Code',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder<bool>(
                future: _shouldShowWeatherTips(),
                builder: (context, snapshot) {
                  if (snapshot.data == true && weatherCode != null) {
                    return Card(
                      elevation: 2,
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              _getWeatherIcon(weatherCode),
                              size: 40,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Weather Tip',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getWeatherTip(weatherCode, temperature),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              if (temperature != null) const SizedBox(height: 16),
              if (temperature != null)
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildDetailRow('Last Updated', lastUpdate ?? 'N/A'),
                        const SizedBox(height: 8),
                        _buildDetailRow(
                          'Latitude',
                          '${latitude?.toStringAsFixed(2) ?? 'N/A'}°',
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow(
                          'Longitude',
                          '${longitude?.toStringAsFixed(2) ?? 'N/A'}°',
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _indexController.dispose();
    super.dispose();
  }
}
