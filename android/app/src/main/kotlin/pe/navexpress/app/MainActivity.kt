package pe.navexpress.app

import android.content.Context
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tones: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pe.navexpress.app/feedback")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "success" -> signal(ToneGenerator.TONE_PROP_BEEP, 100, 40)
                    "error" -> signal(ToneGenerator.TONE_SUP_ERROR, 350, 220)
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    // Follows the media volume, like the sound of a video.
    private fun signal(tone: Int, toneMs: Int, vibrationMs: Long) {
        try {
            val generator = tones ?: ToneGenerator(AudioManager.STREAM_MUSIC, 90).also { tones = it }
            generator.startTone(tone, toneMs)
        } catch (_: RuntimeException) {
            // The audio system is busy: the vibration is enough.
        }
        @Suppress("DEPRECATION")
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createOneShot(vibrationMs, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(vibrationMs)
        }
    }

    override fun onDestroy() {
        tones?.release()
        tones = null
        super.onDestroy()
    }
}
