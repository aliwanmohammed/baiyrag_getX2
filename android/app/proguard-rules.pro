# ─────────────────────────────────────────────────────────────────────────────
# R8 / ProGuard rules for Kafo Hypermarket (release builds).
#
# Flutter, flutter_secure_storage, geolocator, mobile_scanner (ML Kit) and the
# other plugins ship their own consumer rules, so this file stays small.
# If a release build misbehaves (crash on launch, scanner/map/login broken),
# run it with `-printconfiguration` / check `build/app/outputs/mapping/release`
# and add a targeted -keep rule here instead of disabling minification.
# ─────────────────────────────────────────────────────────────────────────────

# Useful stack traces + reflection/serialization metadata.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod,SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Flutter embedding (kept explicitly as a safety net; plugin registration uses
# reflection-like lookups by class name).
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Flutter's optional Play Core deferred-components integration (the app does
# not use deferred components, so these classes are legitimately absent).
-dontwarn com.google.android.play.core.**

# The launcher activity is referenced from the manifest.
-keep class kafo.hypermarket.MainActivity { *; }

# Kotlin metadata used by some plugins.
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.**
