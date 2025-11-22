import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  String temperatureUnit = 'Celsius';
  String windSpeedUnit = 'km/h';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notificationsEnabled = prefs.getBool('notifications') ?? true;
      darkModeEnabled = prefs.getBool('darkMode') ?? false;
      temperatureUnit = prefs.getString('tempUnit') ?? 'Celsius';
      windSpeedUnit = prefs.getString('windUnit') ?? 'km/h';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', notificationsEnabled);
    await prefs.setBool('darkMode', darkModeEnabled);
    await prefs.setString('tempUnit', temperatureUnit);
    await prefs.setString('windUnit', windSpeedUnit);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('temperature');
    await prefs.remove('windSpeed');
    await prefs.remove('weatherCode');
    await prefs.remove('lastUpdate');
    await prefs.remove('requestUrl');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache cleared successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.settings, color: Colors.deepPurple),
                    SizedBox(width: 8),
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Customize your weather app experience',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.notifications,
                  color: Colors.deepPurple,
                ),
                title: const Text('Notifications'),
                subtitle: const Text('Receive weather alerts'),
                trailing: Switch(
                  value: notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });
                    _saveSettings();
                  },
                  activeColor: Colors.deepPurple,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.dark_mode, color: Colors.deepPurple),
                title: const Text('Dark Mode'),
                subtitle: const Text('Enable dark theme'),
                trailing: Switch(
                  value: darkModeEnabled,
                  onChanged: (value) {
                    setState(() {
                      darkModeEnabled = value;
                    });
                    _saveSettings();
                  },
                  activeColor: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.thermostat, color: Colors.deepPurple),
                title: const Text('Temperature Unit'),
                subtitle: Text(temperatureUnit),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Temperature Unit'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            title: const Text('Celsius (°C)'),
                            value: 'Celsius',
                            groupValue: temperatureUnit,
                            onChanged: (value) {
                              setState(() {
                                temperatureUnit = value!;
                              });
                              _saveSettings();
                              Navigator.pop(context);
                            },
                          ),
                          RadioListTile<String>(
                            title: const Text('Fahrenheit (°F)'),
                            value: 'Fahrenheit',
                            groupValue: temperatureUnit,
                            onChanged: (value) {
                              setState(() {
                                temperatureUnit = value!;
                              });
                              _saveSettings();
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.air, color: Colors.deepPurple),
                title: const Text('Wind Speed Unit'),
                subtitle: Text(windSpeedUnit),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Wind Speed Unit'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            title: const Text('Kilometers per hour (km/h)'),
                            value: 'km/h',
                            groupValue: windSpeedUnit,
                            onChanged: (value) {
                              setState(() {
                                windSpeedUnit = value!;
                              });
                              _saveSettings();
                              Navigator.pop(context);
                            },
                          ),
                          RadioListTile<String>(
                            title: const Text('Miles per hour (mph)'),
                            value: 'mph',
                            groupValue: windSpeedUnit,
                            onChanged: (value) {
                              setState(() {
                                windSpeedUnit = value!;
                              });
                              _saveSettings();
                              Navigator.pop(context);
                            },
                          ),
                          RadioListTile<String>(
                            title: const Text('Meters per second (m/s)'),
                            value: 'm/s',
                            groupValue: windSpeedUnit,
                            onChanged: (value) {
                              setState(() {
                                windSpeedUnit = value!;
                              });
                              _saveSettings();
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_sweep, color: Colors.orange),
                title: const Text('Clear Cache'),
                subtitle: const Text('Remove cached weather data'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Cache'),
                      content: const Text(
                        'Are you sure you want to clear all cached weather data?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _clearCache();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.info, color: Colors.deepPurple),
                title: const Text('About'),
                subtitle: const Text('Weather App v1.0'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('About Weather App'),
                      content: const Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Version: 1.0.0'),
                          SizedBox(height: 8),
                          Text('Developed by: Your Name'),
                          SizedBox(height: 8),
                          Text('Data source: Open-Meteo API'),
                          SizedBox(height: 16),
                          Text(
                            '© 2025 Weather App. All rights reserved.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
