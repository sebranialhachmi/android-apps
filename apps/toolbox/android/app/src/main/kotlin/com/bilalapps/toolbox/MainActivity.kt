package com.bilalapps.toolbox

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** الكشاف: تشغيل ضوء الكاميرا مباشرة (لا يحتاج صلاحية الكاميرا). */
class MainActivity : FlutterActivity() {
    private var torchOn = false

    private fun torchCamera(cm: CameraManager): String? = cm.cameraIdList.firstOrNull { id ->
        cm.getCameraCharacteristics(id).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "toolbox/torch").setMethodCallHandler { call, result ->
            try {
                val cm = getSystemService(Context.CAMERA_SERVICE) as CameraManager
                when (call.method) {
                    "available" -> result.success(
                        packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH) && torchCamera(cm) != null
                    )
                    "set" -> {
                        val on = call.arguments as? Boolean ?: false
                        val id = torchCamera(cm)
                        if (id == null) {
                            result.success(false)
                        } else {
                            cm.setTorchMode(id, on)
                            torchOn = on
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.success(false)
            }
        }
    }

    override fun onDestroy() {
        if (torchOn) {
            try {
                val cm = getSystemService(Context.CAMERA_SERVICE) as CameraManager
                torchCamera(cm)?.let { cm.setTorchMode(it, false) }
            } catch (e: Exception) {
            }
        }
        super.onDestroy()
    }
}
