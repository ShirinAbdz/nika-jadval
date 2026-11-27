# جدول کلمات فارسی

## ساخت APK بدون نصب Flutter (GitHub Actions)
1. در github.com یک حساب رایگان بساز و یک repository جدید بساز.
2. همه‌ی فایل‌های این پروژه را در آن آپلود کن (Add file ← Upload files). اگر پوشه‌ی مخفی `.github` آپلود نشد: Add file ← Create new file، مسیر `.github/workflows/build.yml` را بنویس و محتوای فایل `build.yml` را بچسبان.
3. به تب Actions برو. ساخت خودکار شروع می‌شود (حدود ۵ تا ۱۰ دقیقه). اگر شروع نشد، Build APK را انتخاب و Run workflow را بزن.
4. بعد از سبز شدن، وارد آن اجرا شو و در بخش Artifacts فایل `jadval-test-apk` را دانلود کن، زیپ را باز کن و `app-release.apk` را روی گوشی نصب کن.
این APK خرید تستی دارد (بدون بازار سکه اضافه می‌کند). اگر ساخت قرمز شد، متن خطا را برای من بفرست.

## ساخت روی کامپیوتر خودت
```
flutter create --platforms=android --project-name jadval jadval_app
```
پوشه‌های `lib` و `assets` و فایل `pubspec.yaml` را داخل `jadval_app` کپی کن، بعد `flutter pub get` و `flutter run`.

## قبل از انتشار در بازار
1. در `android/app/src/main/AndroidManifest.xml` بالای `<application>` اضافه کن:
```xml
<uses-permission android:name="com.farsitel.bazaar.permission.PAY_THROUGH_BAZAAR" />
<queries><package android:name="com.farsitel.bazaar" /></queries>
```
(در ساخت با GitHub Actions این کار خودکار انجام می‌شود.)
2. در پنل بازار سه محصول **مصرفی** با شناسه‌های `coins_50` (۲۵۰۰ تومان)، `coins_150` (۶۰۰۰ تومان)، `coins_400` (۱۲۰۰۰ تومان) بساز.
3. کلید RSA پنل را در `lib/billing.dart` بگذار.
4. در `build.yml` گزینه‌ی `--dart-define=FAKE_PURCHASE=true` را حذف کن تا خرید واقعی از بازار انجام شود.
5. سرنخ‌ها را یک فارسی‌زبان بخواند. برای تغییر مرحله‌ها `tools/words.txt` را ویرایش کن و `python3 tools/gen.py assets/levels.json` را اجرا کن.

## ظاهر جدید (فانتزی ایرانی)
فایل‌های `lib/theme.dart` (پالت)، `lib/widgets.dart` (پس‌زمینه‌ی قصر، قاب طلایی، دکمه‌ها، صندوقچه) و `lib/screens.dart` (صفحه‌ها) ظاهر بازی را می‌سازند. همه‌چیز با کد کشیده شده و asset تصویری ندارد، پس حجم APK تقریباً تغییری نمی‌کند.
