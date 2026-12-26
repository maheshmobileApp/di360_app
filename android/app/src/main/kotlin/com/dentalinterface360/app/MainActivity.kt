package com.dentalinterface360.app

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "di360/google_places_identity",
        ).setMethodCallHandler { call, result ->
            if (call.method != "getAndroidAppIdentity") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            try {
                result.success(
                    mapOf(
                        "packageName" to packageName,
                        "certificateSha1" to getSigningCertificateSha1(),
                    ),
                )
            } catch (_: Exception) {
                result.error(
                    "APP_IDENTITY_ERROR",
                    "Unable to read the Android app signing identity.",
                    null,
                )
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun getSigningCertificateSha1(): String {
        val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES,
            )
        } else {
            packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNATURES,
            )
        }
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.signingInfo?.apkContentsSigners
        } else {
            packageInfo.signatures
        }
        val signature = signatures?.firstOrNull()
            ?: throw IllegalStateException("Signing certificate is unavailable.")

        return MessageDigest.getInstance("SHA-1")
            .digest(signature.toByteArray())
            .joinToString("") { byte -> "%02X".format(byte.toInt() and 0xFF) }
    }
}
