# R8 keep rules for the release build (isMinifyEnabled = true).
# Plugins that ship consumer rules (flutter, webview_flutter_android, video_player,
# image_picker, share_plus, permission_handler, app_links, device_info_plus,
# url_launcher, flutter_secure_storage via Tink, pdfx via android.graphics.pdf)
# need nothing here. Only the cases below rely on reflection or serialisation.

# flutter_local_notifications persists scheduled notifications as JSON through
# Gson, which reads field names and generic types by reflection. R8 full mode
# would rename the model fields and strip the TypeToken signatures, so scheduled
# notifications would fail to load after a restart.
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature, *Annotation*, InnerClasses, EnclosingMethod

# AndroidX FileProvider (declared in the manifest, resolved by class name when
# opening downloaded files). The manifest entry already keeps the class; this
# guards the metadata parsing path against full-mode merging.
-keep class androidx.core.content.FileProvider { *; }

# App code invoked through MethodChannel by name (DownloadsChannel / MainActivity).
-keep class com.secondcareers.second_careers.** { *; }

# Optional Play Core split-install classes that the Flutter embedding references
# but the app does not bundle (deferred components are not used).
-dontwarn com.google.android.play.core.**
