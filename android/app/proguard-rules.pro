# Keep Firebase ComponentRegistrar constructors from being stripped by R8 full-mode
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepclassmembers class * implements com.google.firebase.components.ComponentRegistrar {
    <init>();
}
-dontwarn com.google.firebase.**
