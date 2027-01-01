# My Bible – كتابي المقدس (نسخة الويب وPWA)

نسخة مستقلة تماماً من تطبيق **My Bible – كتابي المقدس** مهيأة للعمل كـ **Progressive Web App (PWA)** قابلة للتثبيت والعمل دون اتصال بالإنترنت، مع الحفاظ الكامل على المشروع الأصلي لنظام Android في مساره المنفصل دون أي تعديل.

---

## 1. مسارات المشاريع

- **المشروع الأصلي (Android / Google Play):** `E:\bible_tracker\bible-2` (محفوظ دون أي تعديل).
- **النسخة الاحتياطية للمشروع الأصلي:** `E:\MyBible\MyBible-Android-Backup`
- **نسخة الويب والـ PWA:** `E:\MyBible\MyBible-PWA`

---

## 2. مكونات الـ PWA المضافة

- [web/manifest.json](web/manifest.json): إعدادات التطبيق المثبّت (`My Bible – كتابي المقدس`، `standalone`، `rtl`، `ar`، الألوان، وأيقونات `192x192` و`512x512` العادية و`maskable`).
- [web/index.html](web/index.html): ترويسات PWA وiOS Safari (`apple-touch-icon`)، شاشة إقلاع فورية، بانر التحديث المركزي، وزر وإرشادات التثبيت.
- [web/flutter_bootstrap.js](web/flutter_bootstrap.js): تهيئة Flutter 3.41.6 مع `useLocalCanvasKit: true` لتشغيل CanvasKit محلياً دون الاعتماد على CDN خارجي عند انقطاع الإنترنت.
- [web/sw.js](web/sw.js): Service Worker مخصص يعتمد استراتيجيات تخزين متدرجة:
  - **Network-First** لملفات HTML (`index.html`) و`flutter_bootstrap.js` و`main.dart.js` و`version.json` و`pwa.js` لضمان وصول التحديثات الجديدة وعدم حجبها، مع الرجوع للنسخة المخزنة عند انقطاع الإنترنت.
  - **Cache-First** للأصول الثابتة (`canvaskit/`، الخطوط، الصور، نصوص الكتاب المقدس، الأسفار القانونية، والتفاسير) داخل كاش مرقّم بالإصدار.
  - **Stale-While-Revalidate / Cache-First** لخطوط Google Fonts الاختيارية عند استخدامها.
  - تنظيف تلقائي لملفات الكاش القديمة عند تفعيل الإصدار الجديد دون المساس بـ `localStorage`.
- [web/pwa.js](web/pwa.js): إدارة التسجيل، اكتشاف التحديثات، زر التثبيت (`beforeinstallprompt` + تعليمات Safari على iPhone والمتصفحات الأخرى)، وتخزين الأصول الإضافية في الخلفية (`WARM_CACHE_OFFLINE`).
- [tool/build_web.ps1](tool/build_web.ps1): سكربت بناء ينفذ `flutter analyze` و`flutter build web --release` ثم يوسم `build/web/sw.js` بمعرّف بناء فريد (`CACHE_VERSION`).

---

## 3. متطلبات التوافق مع Flutter Web التي تم حلها

| المكون / المكتبة | الحالة قبل التعديل | الحل المنفذ في نسخة PWA |
|---|---|---|
| `commentary_service.dart` (`dart:io` `gzip`) | غير متوافق مع Web (يفشل التجميع) | إنشاء [gzip_decoder.dart](lib/services/gzip_decoder.dart) لاستخدام `dart:io` على الموبايل و`DecompressionStream('gzip')` في المتصفح على Web مع دعم فك الضغط التلقائي من الخادم |
| `verse_image_maker_screen.dart` (`dart:io` + `gal`) | غير متوافق مع Web (يفشل التجميع) | إنشاء [verse_image_saver.dart](lib/services/verse_image_saver.dart) للحفاظ على `Gal` على الموبايل، وتنزيل PNG مباشرة أو مشاركتها عبر Web Share API على Web |
| `flutter_local_notifications` + `MethodChannel` | غير مدعوم على Web للجدولة اليومية في الخلفية | عزل استدعاءات Android في [notification_service.dart](lib/services/notification_service.dart) وتوفير إشعار تجريبي فوري عبر Web Notification API في [web_notification_helper_web.dart](lib/services/web_notification_helper_web.dart) مع توضيح القيد في الإعدادات |
| `shared_preferences` | متوافق | يعمل عبر `localStorage` ويحفظ الملاحظات والعلامات والتظليل والإنجاز محلياً حتى مع التحديثات وانقطاع الإنترنت |
| `google_fonts` | يعمل عند الاتصال فقط | تم تخزين الخطوط المدمجة (`Amiri` و`Cairo` و`ScheherazadeNew`) محلياً، كما يدعم `sw.js` تخزين خطوط Google Fonts التي يختارها المستخدم للعمل Offline لاحقاً |
| استجابة الشاشات (`Responsive`) | تصميم موبايل ممتد على الشاشات الواسعة | إضافة إطار متجاوب للشاشات أكبر من `860px` في [bible_tracker_app.dart](lib/app/bible_tracker_app.dart) على Web فقط دون تغيير تصميم الموبايل |

---

## 4. أوامر البناء والتشغيل محلياً

### البناء الأساسي عبر Flutter:
```powershell
flutter pub get
flutter build web --release
```

### البناء الموصى به للـ PWA (يولّد وسم إصدار تلقائي في `sw.js`):
```powershell
powershell -ExecutionPolicy Bypass -File .\tool\build_web.ps1
```

### التشغيل المحلي للاختبار:
يجب تشغيل نسخة الويب عبر خادم HTTP محلي (وليس فتح `index.html` مباشرة عبر `file://`):
```powershell
cd build\web
python -m http.server 8080
```
أو باستخدام Node.js:
```powershell
npx serve build/web -l 8080
```
ثم افتح المتصفح على: `http://localhost:8080`

---

## 5. النشر وتطبيق التحديثات مستقبلاً

1. **النشر الأول:** ارفع كامل محتويات مجلد `build/web/` إلى الاستضافة (مثل Firebase Hosting أو Cloudflare Pages أو Netlify أو خادم HTTPS الخاص بك).
   > ملاحظة مهمة: يجب أن يعمل الموقع عبر **HTTPS** على الاستضافة الحقيقية لكي يعمل Service Worker وإمكانية التثبيت (باستثناء `localhost` أثناء الاختبار).
2. **إعدادات الخادم الموصى بها:**
   - اجعل `Cache-Control: no-cache` لملفات `sw.js` و`index.html` و`version.json` و`flutter_bootstrap.js`.
   - اسمح بتقديم ملفات `.json.gz` كبيانات ثنائية أو مع `Content-Encoding: gzip` (التطبيق يتعامل مع الحالتين تلقائياً).
3. **إصدار تحديث جديد مستقبلاً:**
   - عدّل الكود أو الأصول داخل `E:\MyBible\MyBible-PWA`.
   - (يفضّل) زيادة رقم الإصدار في `pubspec.yaml` (مثل `1.0.1+2`).
   - نفّذ `.\tool\build_web.ps1` (أو `flutter build web --release`).
   - ارفع ملفات `build/web/` الجديدة إلى الاستضافة.
   - سيكتشف التطبيق لدى المستخدمين وجود تحديث تلقائياً عند الاتصال ويعرض: **«يتوفر تحديث جديد لتطبيق My Bible»** مع زر **«تحديث الآن»** دون فقدان أي بيانات محلية.

---

## 6. بناء نسخة Android مستقبلاً

يظل مشروع Android الأصلي في `E:\bible_tracker\bible-2` معزولاً تماماً ولم يتأثر بأي تعديل خاص بالويب، ويمكن بناؤه ونشره على Google Play بالطريقة المعتادة في أي وقت:
```powershell
cd E:\bible_tracker\bible-2
flutter build appbundle --release
```
