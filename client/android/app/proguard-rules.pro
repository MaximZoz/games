# R8 для release. Плагины (Firebase, Play, Flutter embedding) приносят
# свои consumer rules. Здесь только то, что без явного keep ищется по имени.

-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# JNI Flutter ищет эти классы по имени.
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }

-keep class com.zozugames.app.MainActivity { *; }

# flutter_local_notifications сериализует payload через Gson.
-keep class com.dexterous.** { *; }
-dontwarn sun.misc.**

# Flutter 3.27 держит в embedding FlutterPlayStoreSplitApplication и
# PlayStoreDeferredComponentManager. Они ссылаются на старый Play Core
# (splitcompat, splitinstall, com.google.android.play.core.tasks).
# Deferred components не используем, эти классы не загружаются.
# Монолит play:core:1.10.3 закрывает ссылки, но дублирует app-update
# из in_app_update — release AAB падает на checkDevReleaseDuplicateClasses.
-dontwarn com.google.android.play.core.**
