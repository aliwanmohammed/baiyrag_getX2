# Android Release Signing — BHM

## 1) Create the private keystore on Windows
Run from the project root:

```powershell
mkdir android\keystore
keytool -genkeypair -v -keystore android\keystore\bhm-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias bhm-upload
```

Choose and keep the passwords privately.

## 2) Create `android/key.properties`
Copy `android/key.properties.example` to `android/key.properties` and set:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=bhm-upload
storeFile=../keystore/bhm-upload.jks
```

## 3) Build

```powershell
flutter clean
flutter pub get
flutter build appbundle --release
```

Output:
`build/app/outputs/bundle/release/app-release.aab`

The project now refuses to build a release with the Debug signing key. This is intentional: a production release must use the private release/upload keystore.
