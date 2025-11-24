# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Google ML Kit
-dontwarn com.google.mlkit.**
-keep class com.google.mlkit.** { *; }


# Google ML Kit - Text Recognition
# Suppress warnings for optional language dependencies that are not included
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Google Play Services & Play Core
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# AndroidX Camera
-keep class androidx.camera.** { *; }
-dontwarn androidx.camera.**

# General
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod


# Keep generic ML Kit classes if necessary (usually not needed for just text recognition, but good practice if issues persist)
-keep class com.google.mlkit.vision.text.** { *; }
