package com.example.meeting

import com.amazonaws.services.chime.flutterdemo.MethodChannelCoordinator
import com.amazonaws.services.chime.flutterdemo.NativeViewFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var methodChannel: MethodChannelCoordinator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannelCoordinator(
            flutterEngine.dartExecutor.binaryMessenger,
            this,
        )
        methodChannel?.setupMethodChannel()
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "videoTile",
            NativeViewFactory(),
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        val permissionsManager = methodChannel?.permissionsManager ?: return super.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults,
        )
        when (requestCode) {
            permissionsManager.AUDIO_PERMISSION_REQUEST_CODE -> {
                methodChannel?.permissionsManager?.audioCallbackReceived()
            }
            permissionsManager.VIDEO_PERMISSION_REQUEST_CODE -> {
                methodChannel?.permissionsManager?.videoCallbackReceived()
            }
            else -> super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }
}
