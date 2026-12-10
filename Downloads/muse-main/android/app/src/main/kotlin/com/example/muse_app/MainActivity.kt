package com.example.muse_app

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.muse_app/android_identity"
        ).setMethodCallHandler { call, result ->
            if (call.method != "getIdentity") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            try {
                val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    packageManager.getPackageInfo(
                        packageName,
                        PackageManager.GET_SIGNING_CERTIFICATES
                    )
                } else {
                    @Suppress("DEPRECATION")
                    packageManager.getPackageInfo(
                        packageName,
                        PackageManager.GET_SIGNATURES
                    )
                }
                val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    packageInfo.signingInfo?.apkContentsSigners
                } else {
                    @Suppress("DEPRECATION")
                    packageInfo.signatures
                }
                val signature = signatures?.firstOrNull()
                if (signature == null) {
                    result.error(
                        "ANDROID_IDENTITY_UNAVAILABLE",
                        "App signing certificate is unavailable.",
                        null
                    )
                    return@setMethodCallHandler
                }

                val certificateSha1 = MessageDigest.getInstance("SHA-1")
                    .digest(signature.toByteArray())
                    .joinToString("") { "%02X".format(it) }
                result.success(
                    mapOf(
                        "packageName" to packageName,
                        "certificateSha1" to certificateSha1
                    )
                )
            } catch (error: Exception) {
                result.error(
                    "ANDROID_IDENTITY_UNAVAILABLE",
                    error.message ?: "Could not read app signing identity.",
                    null
                )
            }
        }
    }
}
