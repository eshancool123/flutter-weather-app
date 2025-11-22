import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class ForecastPage extends StatefulWidget {
  const ForecastPage({super.key});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  bool isLoading = false;
  String? errorMessage;
  List<Map<String, dynamic>> forecastData = [];
  double? latitude;
  double? longitude;

  @override
  void initState() {
    super.initState();
    _fetchForecast();
  }

  Future<void> _fetchForecast() async {
    // Default coordinates (can be updated from shared preferences)
    latitude = 7.24;
    longitude = 80.42;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url =
          'https://api.open-meteo.com/v1/forecast?'
          'latitude=${latitude!.toStringAsFixed(2)}&'
          'longitude=${longitude!.toStringAsFixed(2)}&'
          'daily=temperature_2m_max,temperature_2m_min,precipitation_sum,weathercode&'
          'timezone=auto';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final daily = data['daily'];

        List<Map<String, dynamic>> forecast = [];
        for (int i = 0; i < daily['time'].length; i++) {
          forecast.add({
            'date': daily['time'][i],
            'tempMax': daily['temperature_2m_max'][i],
            'tempMin': daily['temperature_2m_min'][i],
            'precipitation': daily['precipitation_sum'][i],
            'weatherCode': daily['weathercode'][i],
          });
        }

        setState(() {
          forecastData = forecast;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load forecast');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load forecast. Please check your connection.';
      });
    }
  }

  String _getWeatherDescription(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    if (code <= 82) return 'Showers';
    if (code <= 86) return 'Snow';
    if (code <= 99) return 'Storm';
    return 'Unknown';
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud;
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
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _fetchForecast,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchForecast,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: forecastData.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        elevation: 4,
                        color: Colors.deepPurple.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.calendar_month,
                                    color: Colors.deepPurple,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '7-Day Forecast',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Lat: ${latitude!.toStringAsFixed(2)}°, Lon: ${longitude!.toStringAsFixed(2)}°',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final forecast = forecastData[index - 1];
                  final date = DateTime.parse(forecast['date']);
                  final isToday = index == 1;

                  return Card(
                    elevation: isToday ? 6 : 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      decoration: isToday
                          ? BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.deepPurple.shade400,
                                  Colors.deepPurple.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            )
                          : null,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isToday
                                ? Colors.white.withOpacity(0.2)
                                : Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getWeatherIcon(forecast['weatherCode']),
                            color: isToday ? Colors.white : Colors.deepPurple,
                            size: 32,
                          ),
                        ),
                        title: Text(
                          isToday
                              ? 'Today'
                              : DateFormat('EEEE, MMM d').format(date),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isToday ? Colors.white : Colors.black87,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              _getWeatherDescription(forecast['weatherCode']),
                              style: TextStyle(
                                color: isToday ? Colors.white70 : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.water_drop,
                                  size: 14,
                                  color: isToday ? Colors.white70 : Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${forecast['precipitation'].toStringAsFixed(1)} mm',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isToday
                                        ? Colors.white70
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${forecast['tempMax'].toStringAsFixed(1)}°',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isToday ? Colors.white : Colors.black87,
                              ),
                            ),
                            Text(
                              '${forecast['tempMin'].toStringAsFixed(1)}°',
                              style: TextStyle(
                                fontSize: 14,
                                color: isToday ? Colors.white70 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
