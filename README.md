# 🏆 World Cup App

یک اپلیکیشن Flutter برای پیگیری مسابقات جام جهانی فوتبال با داده‌های واقعی از API.

## ✨ ویژگی‌ها

### 📊 نمایش داده‌های زنده
- **مسابقات فعلی**: لیست کامل مسابقات با نتایج
- **جدول گروه‌ها**: رتبه‌بندی تیم‌ها در هر گروه
- **مراحل حذفی**: نمایش براکت و تیم‌های کوالیفایی‌شده
- **جزئیات مسابقه**: امار کامل هر مسابقه

### 🌟 بهترین بازیکنان تورنمنت
- ⚽ **برترین گلزنان** - بازیکنان با بیشترین گل
- 🎯 **برترین پاس‌گل‌دهندگان** - سازندگان گل‌ها
- 🛡️ **بیشترین کلین شیت** - دفاع‌های محکم

### 🎨 طراحی کاربرپسند
- رابط کاربری زیبا و مدرن
- پشتیبانی کامل فارسی (RTL)
- طراحی ریسپانسیو برای تمام اندازه‌های صفحه
- رنگ‌های جام جهانی (سبز و طلایی)

### 🔄 داده‌های واقعی
- اتصال به **Zafronix World Cup API**
- به‌روزرسانی خودکار اطلاعات
- پیش‌فرض‌های هوشمند اگر API در دسترس نباشد

## 🚀 شروع سریع

### نیازمندی‌ها
- Flutter SDK 3.12.2 یا بالاتر
- Dart 3.12.2 یا بالاتر
- Android Studio یا VS Code

### نصب و راه‌اندازی

```bash
# Clone کردن repository
git clone https://github.com/nimaforo/worldcup-app-.git
cd worldcup_app

# دریافت dependencies
flutter pub get

# اجرای اپلیکیشن
flutter run
```

## 📱 صفحات اصلی

### 🎯 صفحه خانگی
لیست تمام مسابقات تورنمنت جاری با:
- نام تیم‌ها و نتایج
- زمان شروع
- مرحله (گروهی/حذفی)

### 📊 صفحه جزئیات مسابقه
اطلاعات جامع درباره یک مسابقه:
- نتیجه کامل
- گل‌زنان و زمان‌های گل
- آمار مسابقه (مالکیت توپ، شوت‌ها، خطاها)
- اطلاعات استادیوم و داور
- **بهترین بازیکنان تورنمنت** (واقعی از API)

### 🏅 صفحه جدول گروه‌ها
رتبه‌بندی زنده تیم‌ها با:
- امتیازات و تفاضل گل‌ها
- تیم‌های صعودی و خروجی
- جدول سری A تا L

### 🎪 صفحه مراحل حذفی
نمایش براکت کامل:
- مسابقات 16‌م نهایی
- چهارنهایی‌ها
- نیمه‌نهایی‌ها
- دیدار برای مقام سوم
- فینال

### 👥 صفحه لیست بازیکنان
کادر کامل تیم‌ها:
- نام، مسلط، تیم باشگاهی
- گل‌های تاریخی
- اطلاعات جسمانی

## 🏗️ معماری

```
worldcup_app/
├── lib/
│   ├── models/
│   │   └── match_model.dart           # مدل داده‌های مسابقه
│   ├── services/
│   │   └── api_service.dart           # اتصال به API
│   ├── screens/
│   │   ├── home_screen.dart           # صفحه خانگی
│   │   ├── match_detail_screen.dart   # جزئیات مسابقه + بهترین بازیکنان
│   │   ├── standings_screen.dart      # جدول گروه‌ها
│   │   ├── knockout_screen.dart       # مراحل حذفی
│   │   └── team_squad_screen.dart     # لیست بازیکنان
│   └── main.dart                      # نقطه ورود
└── assets/
    └── images/                        # لوگوهای تورنمنت
```

## 🔌 API Integration

### Zafronix World Cup API
- **Base URL**: `https://api.zafronix.com/fifa/worldcup/v1`
- **Authentication**: Header `X-API-Key`

### Endpoints استفاده‌شده
```dart
GET /matches?year={year}              // لیست مسابقات
GET /standings?year={year}             // جدول گروه‌ها
GET /bracket?year={year}               // مراحل حذفی
GET /teams/{name}/roster?year={year}   // لیست بازیکنان
```

### داده‌های بهترین بازیکنان
```dart
getTopScorers()      // استخراج از goals[] array
getTopAssists()      // استخراج از goals[].assist field
getTopGoalkeepers()  // محاسبه شده از match scores
```

## 🎨 مقاطع رنگی

```
- Primary: #003F2D (سبز تیم ملی)
- Accent: #D4AF37 (طلایی)
- Error: #E53935 (قرمز)
- Success: #43A047 (سبز)
- Info: #1E88E5 (آبی)
```

## 🛠️ فنی‌ات

### Dependencies
```yaml
flutter:
  sdk: flutter
http: ^1.2.0                    # HTTP requests
cupertino_icons: ^1.0.8         # iOS icons
```

### مواد اصلی
- **HTTP Client**: http package
- **JSON Parsing**: dart:convert
- **State Management**: setState (StatefulWidget)
- **UI**: Material Design 3

## 📝 کد مثال

### دریافت بهترین گلزنان
```dart
final scorers = await _apiService.getTopScorers(year: '2026');
// Result: List<Map<String, dynamic>>
// [
//   {'name': 'Player Name', 'team': 'Team', 'goals': 10}
// ]
```

### نمایش در UI
```dart
_buildPerformerSection(
  title: '⚽ برترین گلزنان',
  icon: Icons.sports_soccer,
  iconColor: Color(0xFFE53935),
  performers: _topScorers,
)
```

## 🐛 مدیریت خطا

اپلیکیشن دارای مکانیزم fallback قوی است:
- اگر API دسترسی نداشته باشد → داده‌های نمونه
- اگر سال نامعتبر باشد → پیام خطای دوستانه
- اگر داده جزئی باشد → نمایش آنچه موجود است

## 🚀 بهبودی‌های آتی

- [ ] نوتیفیکیشن‌های لحظه‌ای گل‌ها
- [ ] ذخیره مسابقات مورد علاقه (Local Storage)
- [ ] نمودارهای آماری پیشرفته
- [ ] ویدیوی گل‌ها
- [ ] شبکه‌های اجتماعی اشتراک‌گذاری
- [ ] حالت تیره (Dark Mode)

## 📊 نسخه‌ها

### v1.0.0 (Current)
- نمایش مسابقات و نتایج
- جدول گروه‌ها و مراحل حذفی
- بهترین بازیکنان (واقعی از API)
- پشتیبانی کامل فارسی

## 👨‍💻 توسعه‌دهنده

**Nima Foro**
- GitHub: [@nimaforo](https://github.com/nimaforo)
- Email: nima.foro@example.com

## 📄 لایسنس

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 تشکر

- [Zafronix](https://zafronix.com) برای API عالی
- [Flutter Community](https://flutter.dev) برای framework فوق‌العاده
- تمام contributors و testers

## 📞 پشتیبانی

اگر مشکلی پیدا کردید یا پیشنهاد دارید:
- Issues: [Create an issue](https://github.com/nimaforo/worldcup-app-/issues)
- Pull Requests: ما از PR‌ها استقبال می‌کنیم!

---

**نکته**: این اپلیکیشن برای مقاصد آموزشی و سرگرمی ساخته شده است.
