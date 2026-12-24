# -- R8 Code Optimization & Obfuscation -----------------------------------------
-repackageclasses ''
-allowaccessmodification

# -- Source File Masking & Stack Trace De-obfuscation ---------------------------
-renamesourcefileattribute SourceFile
-keepattributes SourceFile,LineNumberTable
-overloadaggressively
-optimizationpasses 5

# -- Anti-Tamper & Security Hardening -------------------------------------------
-dontusemixedcaseclassnames
-flattenpackagehierarchy ''

# -- Flutter Core ---------------------------------------------------------------
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.engine.FlutterJNI { *; }
-dontwarn io.flutter.**

# -- Muslim Hub Native Kotlin Components, Custom Views, Services & Widgets ------
-keep class com.smartailabs.muslim.hub.** { *; }
-keepclassmembers class * extends android.view.View {
    public <init>(android.content.Context);
    public <init>(android.content.Context, android.util.AttributeSet);
    public <init>(android.content.Context, android.util.AttributeSet, int);
}
-keepclassmembers class * extends android.appwidget.AppWidgetProvider { *; }

# -- WorkManager Background Workers ---------------------------------------------
-keep class androidx.work.** { *; }
-dontwarn androidx.work.**

# -- Audio Service & Background Playback (Quran & Adhan) ------------------------
-keep class com.ryanheise.audioservice.** { *; }
-keep class com.ryanheise.just_audio.** { *; }
-keep class androidx.media3.** { *; }
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.ryanheise.**
-dontwarn androidx.media3.**
-dontwarn com.google.android.exoplayer2.**

# -- Location & Geocoding Services ----------------------------------------------
-keep class com.baseflow.geolocator.** { *; }
-dontwarn com.baseflow.geolocator.**

# -- Local Notifications & Exact Alarms (Daily Namaz Alarms) --------------------
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

# -- SQLite Database ------------------------------------------------------------
-keep class com.tekartik.sqflite.** { *; }
-dontwarn com.tekartik.sqflite.**

# -- Firebase Analytics & Crashlytics (if present) ------------------------------
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# -- JNI & Native Methods -------------------------------------------------------
-keepclasseswithmembernames class * {
    native <methods>;
}

# -- Google Play Core (In-App Updates & Reviews) --------------------------------
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# -- Strip Verbose/Debug Android Logging in Release Builds ----------------------
-assumenosideeffects class android.util.Log {
    public static *** v(...);
    public static *** d(...);
    public static *** i(...);
    public static *** w(...);
}

# -- Kotlin & Attributes --------------------------------------------------------
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keepclassmembers enum * { *; }
-dontwarn kotlin.**
-dontwarn kotlinx.**

# -- Clean R8 Diagnostics -------------------------------------------------------
-ignorewarnings
