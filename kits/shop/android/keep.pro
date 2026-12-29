# What Blood calls by name. Everything else that nobody calls is left out of the app. The names stay as they are, so a crash can be read.
-dontobfuscate
-dontwarn **
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keep class com.android.billingclient.api.* { public *; }
