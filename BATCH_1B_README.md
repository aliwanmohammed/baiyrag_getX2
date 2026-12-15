# الدفعة 1ب — طريقة التطبيق

1) خذ commit (أو انسخ المجلد):  git add -A ; git commit -m "before batch 1b"
2) فك الـ ZIP فوق جذر المشروع ووافق على الاستبدال.
3) شغّل:  powershell -ExecutionPolicy Bypass -File .\batch1b_delete_files.ps1
4) flutter clean ; flutter pub get ; flutter analyze ; flutter test
5) شغّل التطبيق وتأكد من: الرئيسية بلا شريط أصفر، تبويب النقاط (يعرض بيانات تجريبية في وضع debug حتى بدون تسجيل دخول)، والدوران مقفول.
   لمراجعة حالة "سجّل الدخول" في النقاط: اجعل pointsPreviewWithoutLogin = false في lib/core/config/app_features.dart
   نسخة Release المحلية:  flutter run --release   (تحذير التوقيع بمفتاح debug طبيعي الآن)

بناء AAB للمتجر  flutter build appbundle --release  سيتوقف عمدًا برسالة واضحة حتى تُنشأ مفاتيح التوقيع يوم النشر.
للتراجع:  git reset --hard
