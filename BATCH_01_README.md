# الدفعة 0 + 1 — طريقة التطبيق

1) خذ commit قبل أي شيء:  git add -A ; git commit -m "before batch 0-1"   (أو انسخ المجلد)
2) فك هذا الـ ZIP فوق جذر المشروع (مكان pubspec.yaml) ووافق على الاستبدال.
3) شغّل سكربت الحذف من جذر المشروع:
     powershell -ExecutionPolicy Bypass -File .\batch01_delete_files.ps1
4) إن كان المشروع على git وكانت هذه الملفات مرفوعة سابقًا، أزلها من التتبع:
     git rm --cached -r --ignore-unmatch testfile albayraq_getx_1.iml android/albayraq_getx_1_android.iml .flutter-plugins-dependencies APPLY_AND_VERIFY.md
5) flutter clean ; flutter pub get ; flutter analyze ; flutter test
6) جرّب على الجهاز/المحاكي (القائمة في رد المحادثة).

للتراجع:  git reset --hard   (إن عملت commit في الخطوة 1)
