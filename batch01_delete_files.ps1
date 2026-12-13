# Run from the PROJECT ROOT (the folder that contains pubspec.yaml):
#   powershell -ExecutionPolicy Bypass -File .\batch01_delete_files.ps1
# Deletes the files that Batch 0 removes. Safe to run twice.
$targets = @(
  "testfile",
  "albayraq_getx_1.iml",
  "android\albayraq_getx_1_android.iml",
  ".flutter-plugins-dependencies",
  "APPLY_AND_VERIFY.md",
  "android\app\src\main\kotlin\BM",
  "android\app\src\main\kotlin\com",
  "lib\features\delivery\presentation\delivery_earnings_screen.dart"
)
foreach ($t in $targets) {
  if (Test-Path $t) { Remove-Item $t -Recurse -Force; Write-Host "deleted   $t" }
  else { Write-Host "not found $t (ok)" }
}
Write-Host ""
Write-Host "Next:  flutter pub get ; flutter analyze ; flutter test"
