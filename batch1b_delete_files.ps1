# شغّله من جذر المشروع (مكان pubspec.yaml):
#   powershell -ExecutionPolicy Bypass -File .\batch1b_delete_files.ps1
# يحذف مفاتيح التوقيع (سننشئ مفتاحًا جديدًا يوم النشر) وملفات الباتشات القديمة.
$targets = @(
  "android\key.properties",
  "android\app\upload-keystore.jks",
  "BATCH_01_README.md",
  "batch01_delete_files.ps1",
  "kafo_batch_0_1.patch",
  "kafo_fixes.patch"
)
foreach ($t in $targets) {
  if (Test-Path $t) { Remove-Item $t -Force; Write-Host "deleted   $t" }
  else { Write-Host "not found $t (ok)" }
}
Write-Host ""
Write-Host "مهم: احذف أي نسخة أخرى من ملف upload-keystore.jks (مجلد التنزيلات، الواتساب، السحابة، ملفات ZIP قديمة)."
Write-Host "بعدها: flutter clean ; flutter pub get ; flutter analyze ; flutter test"
