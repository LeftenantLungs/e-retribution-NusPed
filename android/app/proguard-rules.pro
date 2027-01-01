# Preserve ML Kit, CameraX, and mobile_scanner classes on Android release builds
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class dev.steenbakker.mobile_scanner.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn android.hardware.camera2.**
