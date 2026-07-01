import 'package:flutter/material.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // تعریف رنگ‌های رسمی جام جهانی ۲۰۲۶
  static const Color worldCupGreen = Color(0xFF003F2D); // سبز یشمی تیره رسمی
  static const Color worldCupGold = Color(0xFFD4AF37);  // طلایی لوکس برای جزییات

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: worldCupGreen, // تم سبز جام جهانی ۲۰۲۶
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // آیکون بزرگ فوتبالی با افکت طلایی
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: worldCupGold, width: 2),
                  ),
                  child: const Icon(
                    Icons.sports_soccer_rounded,
                    size: 100,
                    color: worldCupGold,
                  ),
                ),
                const SizedBox(height: 32),
                
                // متون خوش‌آمدگویی
                const Text(
                  'اپلیکیشن جامع جام جهانی ۲۰۲۶',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'آمریکا | کانادا | مکزیک',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const Spacer(),
                
                // دکمه ورود به برنامه
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      // انتقال به صفحه اصلی مسابقات و حذف صفحه ورود از سابقه (Stack)
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: worldCupGold,
                      foregroundColor: worldCupGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'ورود به برنامه',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}