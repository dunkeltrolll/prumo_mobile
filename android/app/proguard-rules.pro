# Regras ProGuard/R8 para Google ML Kit (Language ID e On-Device Translation)
-keep class com.google.mlkit.** { *; }
-keep class com.google_mlkit_language_id.** { *; }
-keep class com.google_mlkit_translation.** { *; }
-keep class com.google_mlkit_commons.** { *; }
-keep class com.google.android.gms.internal.mlkit_language_id.** { *; }
-keep class com.google.android.gms.internal.mlkit_translate.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.internal.mlkit_**

# Regras ProGuard/R8 para audio_service / just_audio_background
-keep class com.ryanheise.audioservice.** { *; }

# Regras ProGuard/R8 para canal nativo de equalizador e efeitos de áudio Android
-keep class com.prumo.prumo_mobile.** { *; }
-keep class android.media.audiofx.** { *; }
