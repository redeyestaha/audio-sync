import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _autoSync = true;
  bool _showSubtitles = true;
  double _defaultPlaybackSpeed = 1.0;
  String _language = 'fa'; // Persian
  String _themeMode = 'system';
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
      _autoSync = prefs.getBool('autoSync') ?? true;
      _showSubtitles = prefs.getBool('showSubtitles') ?? true;
      _defaultPlaybackSpeed = prefs.getDouble('defaultPlaybackSpeed') ?? 1.0;
      _language = prefs.getString('language') ?? 'fa';
      _themeMode = prefs.getString('themeMode') ?? 'system';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _darkMode);
    await prefs.setBool('autoSync', _autoSync);
    await prefs.setBool('showSubtitles', _showSubtitles);
    await prefs.setDouble('defaultPlaybackSpeed', _defaultPlaybackSpeed);
    await prefs.setString('language', _language);
    await prefs.setString('themeMode', _themeMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'تنظیمات پخش',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.speed),
                  title: const Text('سرعت پیش‌فرض پخش'),
                  subtitle: Text('\${_defaultPlaybackSpeed}x'),
                  trailing: DropdownButton<double>(
                    value: _defaultPlaybackSpeed,
                    items: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                      return DropdownMenuItem<double>(
                        value: speed,
                        child: Text('\${speed}x'),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      if (value != null) {
                        setState(() {
                          _defaultPlaybackSpeed = value;
                        });
                        await _saveSettings();
                      }
                    },
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.subtitle),
                  title: const Text('نمایش زیرنویس'),
                  value: _showSubtitles,
                  onChanged: (value) async {
                    setState(() {
                      _showSubtitles = value;
                    });
                    await _saveSettings();
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.sync),
                  title: const Text('همگام‌سازی خودکار'),
                  subtitle: const Text('هماهنگی خودکار متن و صدا'),
                  value: _autoSync,
                  onChanged: (value) async {
                    setState(() {
                      _autoSync = value;
                    });
                    await _saveSettings();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'تنظیمات ظاهری',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('حالت تاریک'),
                  value: _darkMode,
                  onChanged: (value) async {
                    setState(() {
                      _darkMode = value;
                    });
                    await _saveSettings();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.color_lens),
                  title: const Text('حالت تم'),
                  subtitle: Text(
                    _themeMode == 'light' 
                        ? 'روشن' 
                        : _themeMode == 'dark' 
                            ? 'تاریک' 
                            : 'سیستم',
                  ),
                  trailing: DropdownButton<String>(
                    value: _themeMode,
                    items: const [
                      DropdownMenuItem(value: 'system', child: Text('سیستم')),
                      DropdownMenuItem(value: 'light', child: Text('روشن')),
                      DropdownMenuItem(value: 'dark', child: Text('تاریک')),
                    ],
                    onChanged: (value) async {
                      if (value != null) {
                        setState(() {
                          _themeMode = value;
                        });
                        await _saveSettings();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'تنظیمات زبان',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text('زبان برنامه'),
              trailing: DropdownButton<String>(
                value: _language,
                items: const [
                  DropdownMenuItem(value: 'fa', child: Text('فارسی')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'ar', child: Text('العربية')),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    setState(() {
                      _language = value;
                    });
                    await _saveSettings();
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'درباره',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('نسخه برنامه'),
                  subtitle: const Text('1.0.0'),
                ),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('نمایش راهنما'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('راهنمای AudioSync'),
                        content: const SingleChildScrollView(
                          child: Text(
                            'AudioSync یک برنامه برای همگام‌سازی فایل‌های صوتی و متنی است.

'
                            'ویژگی‌ها:
'
                            '• پخش فایل‌های صوتی مختلف
'
                            '• نمایش همگام‌سازی شده زیرنویس
'
                            '• امکان تغییر سرعت پخش
'
                            '• وارد کردن متن و همگام‌سازی با صدا

'
                            'نحوه استفاده:
'
                            '1. فایل صوتی یا متنی را وارد کنید
'
                            '2. در صورت نیاز时间点 را تنظیم کنید
'
                            '3. از پخشکننده برای گوش دادن استفاده کنید',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('بستن'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('کد منبع'),
                  onTap: () {
                    // Open source code repository
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await _saveSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تنظیمات ذخیره شد')),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            ),
            child: const Text('ذخیره تنظیمات'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
