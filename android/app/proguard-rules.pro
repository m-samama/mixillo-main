# Performance optimizations for faster app startup
-allowaccessmodification
-dontpreverify
-repackageclasses ''
-optimizations !code/simplification/arithmetic,!field/*,!class/merging/*

# Keep application class and main entry points
-keep public class * extends android.app.Application
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Service

# Stripe warnings and rules
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivity$g
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter$Args
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter$Error
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningActivityStarter
-dontwarn com.stripe.android.pushProvisioning.PushProvisioningEphemeralKeyProvider
# Keep Stripe classes
-keep class com.stripe.** { *; }

# Firebase optimizations
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# GetX optimizations
-keep class * extends get.** { *; }

# Keep all model classes for proper serialization
-keep class com.mixillo.model.** { *; }