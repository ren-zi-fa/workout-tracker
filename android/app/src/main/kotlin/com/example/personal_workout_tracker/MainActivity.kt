package com.example.personal_workout_tracker

import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "myworkout/instagram_stories"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareToStory" -> {
                        val imagePath = call.argument<String>("imagePath")
                        if (imagePath.isNullOrEmpty()) {
                            result.success(false)
                        } else {
                            result.success(shareToInstagramStory(imagePath))
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Hands [imagePath] to the Instagram Stories composer via the dedicated
     * `ADD_TO_STORY` intent. Returns true when Instagram was launched.
     */
    private fun shareToInstagramStory(imagePath: String): Boolean {
        return try {
            val file = File(imagePath)
            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                file,
            )
            val intent = Intent("com.instagram.share.ADD_TO_STORY").apply {
                setPackage("com.instagram.android")
                setDataAndType(uri, "image/png")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            if (intent.resolveActivity(packageManager) != null) {
                startActivity(intent)
                true
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }
}
