import 'package:flutter/material.dart';
import 'home_screen.dart'; // مسیر صفحه اصلی برنامه شما

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // سال انتخاب‌شده (پیش‌فرض ۲۰۲۶)
  String _selectedYear = '2026';

  // 🎨 تم‌های رنگی و اطلاعات میزبان هر دوره از ۱۹۹۸ تا ۲۰۲۶
  final Map<String, Map<String, dynamic>> _wcData = {
    '2026': {
      'host': 'آمریکا | کانادا | مکزیک',
      'bg': const Color(0xFF003F2D),
      'accent': const Color(0xFFE5C158),
    },
    '2022': {
      'host': 'قطر',
      'bg': const Color(0xFF58111A),
      'accent': const Color(0xFFEEC772),
    },
    '2018': {
      'host': 'روسیه',
      'bg': const Color(0xFF881337),
      'accent': const Color(0xFFF59E0B),
    },
    '2014': {
      'host': 'برزیل',
      'bg': const Color(0xFF047857),
      'accent': const Color(0xFFFACC15),
    },
    '2010': {
      'host': 'آفریقای جنوبی',
      'bg': const Color(0xFFD97706),
      'accent': const Color(0xFF10B981),
    },
    '2006': {
      'host': 'آلمان',
      'bg': const Color(0xFF1F2937),
      'accent': const Color(0xFFEF4444),
    },
    '2002': {
      'host': 'کره جنوبی | ژاپن',
      'bg': const Color(0xFF1D4ED8),
      'accent': const Color(0xFFDC2626),
    },
    '1998': {
      'host': 'فرانسه',
      'bg': const Color(0xFF1E3A8A),
      'accent': const Color(0xFFEF4444),
    },
  };

  // دریافت اطلاعات دوره جاری
  Color get bgColor => _wcData[_selectedYear]?['bg'] ?? const Color(0xFF003F2D);
  Color get accentColor => _wcData[_selectedYear]?['accent'] ?? const Color(0xFFE5C158);
  String get hostText => _wcData[_selectedYear]?['host'] ?? '';

  // 🖼️ مسیر فایل لوگوی اختصاصی
  String get logoPath => 'assets/images/logo_$_selectedYear.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        color: bgColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              children: [
                // 🌐 دکمه انتخاب سال در بالای صفحه خوش‌آمدگویی
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedYear,
                        dropdownColor: bgColor,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        onChanged: (String? newYear) {
                          if (newYear != null) {
                            setState(() {
                              _selectedYear = newYear;
                            });
                          }
                        },
                        items: _wcData.keys.map((String year) {
                          return DropdownMenuItem<String>(
                            value: year,
                            child: Text('جام جهانی $year'),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // 🏆 لوگوی جام جهانی انتخاب‌شده
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    key: ValueKey<String>(_selectedYear),
                    height: 140,
                    width: 140,
                    alignment: Alignment.center,
                    child: Image.asset(
                      logoPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: accentColor, width: 2),
                          ),
                          child: Icon(Icons.sports_soccer_rounded, size: 64, color: accentColor),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 📝 عنوان برنامه‌ متناسب با سال
                Text(
                  'اپلیکیشن جامع جام جهانی $_selectedYear',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // 📍 نام میزبان/کشورها
                Text(
                  hostText,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),

                const Spacer(),

                // 🔘 دکمه ورود به برنامه (پاس دادن سال به صفحه هوم)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomeScreen(selectedYear: _selectedYear),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.black87,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'ورود به برنامه',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}