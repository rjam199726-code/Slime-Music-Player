package com.unicornsonlsd.finamp

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Shader
import android.os.Build
import android.graphics.Path
import android.graphics.drawable.Icon
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.net.Uri
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import android.view.KeyEvent
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

private const val SHUFFLE = "finamp.widget.SHUFFLE"
private const val REPEAT = "finamp.widget.REPEAT"

class FinampWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        val playing = data.getBoolean("playing", false)
        val views = RemoteViews(context.packageName, R.layout.fw_widget)
        views.setTextViewText(R.id.title, data.getString("title", "Finamp"))
        val art = data.getString("art", null)?.let { load(context, Uri.parse(it)) }
        if (art != null) views.setImageViewBitmap(R.id.art, art)
        else views.setImageViewResource(R.id.art, R.drawable.fw_dragon)
        views.setImageViewResource(R.id.play, if (playing) R.drawable.fw_pause else R.drawable.fw_play)
        views.setOnClickPendingIntent(R.id.prev, key(context, KeyEvent.KEYCODE_MEDIA_PREVIOUS))
        views.setOnClickPendingIntent(R.id.play, key(context, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE))
        views.setOnClickPendingIntent(R.id.next, key(context, KeyEvent.KEYCODE_MEDIA_NEXT))
        val shuffle = data.getBoolean("shuffle", false)
        val repeat = data.getInt("repeat", 0)
        views.setImageViewResource(R.id.shuffle, if (shuffle) R.drawable.fw_shuffle_on else R.drawable.fw_shuffle_off)
        views.setImageViewResource(R.id.repeat, when (repeat) { 1 -> R.drawable.fw_repeat_on; 2 -> R.drawable.fw_repeat_one; else -> R.drawable.fw_repeat_off })
        views.setOnClickPendingIntent(R.id.shuffle, mode(context, SHUFFLE))
        views.setOnClickPendingIntent(R.id.repeat, mode(context, REPEAT))
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
            views.setOnClickPendingIntent(R.id.art, PendingIntent.getActivity(context, 0, it, PendingIntent.FLAG_IMMUTABLE))
        }
        state = data.all.toMap()
        views.setImageViewIcon(R.id.bar, Icon.createWithBitmap(drawBar(context, manager, ids)))
        manager.updateAppWidget(ids, views)
        handler.removeCallbacksAndMessages(null)
        if (playing) tick(context.applicationContext)
    }

    private fun mode(context: Context, action: String): PendingIntent {
        val intent = Intent(context, FinampWidget::class.java).setAction(action)
        return PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action != SHUFFLE && action != REPEAT) return super.onReceive(context, intent)
        val pending = goAsync()
        val app = context.applicationContext
        var browser: MediaBrowserCompat? = null
        val callback = object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() {
                val controls = MediaControllerCompat(app, browser!!.sessionToken).transportControls
                // Finamp keeps shuffle and repeat in its own queue, so ask it to toggle them
                controls.sendCustomAction(if (action == SHUFFLE) "shuffle" else "widgetRepeat", null)
                browser?.disconnect()
                pending.finish()
            }
            override fun onConnectionFailed() = pending.finish()
        }
        browser = MediaBrowserCompat(app, ComponentName(app, "com.ryanheise.audioservice.AudioService"), callback, null)
        browser.connect()
    }

    private fun key(context: Context, code: Int): PendingIntent {
        val intent = Intent(Intent.ACTION_MEDIA_BUTTON)
            .setComponent(ComponentName(context, "com.ryanheise.audioservice.MediaButtonReceiver"))
            .putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, code))
        return PendingIntent.getBroadcast(context, code, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }

    private class Wave(val color: Int, val height: Double, val spread: Double, val speed: Double)

    companion object {
        private val handler = Handler(Looper.getMainLooper())
        private var state: Map<String, Any?> = emptyMap()

        // Redraws only the progress bar, about 15 times a second, while the screen is on
        private fun tick(context: Context) {
            val awake = (context.getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive
            if (awake) {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(ComponentName(context, FinampWidget::class.java))
                if (ids.isEmpty()) return
                val views = RemoteViews(context.packageName, R.layout.fw_widget)
                views.setImageViewIcon(R.id.bar, Icon.createWithBitmap(drawBar(context, manager, ids)))
                manager.partiallyUpdateAppWidget(ids, views)
            }
            handler.postDelayed({ tick(context) }, if (awake) 8L else 1000L)
        }

        private fun number(key: String) = (state[key] as? Number)?.toLong() ?: 0L

        private fun drawBar(context: Context, manager: AppWidgetManager, ids: IntArray): Bitmap {
            val dp = minOf(context.resources.displayMetrics.density, 3f)
            val options = manager.getAppWidgetOptions(ids.first())
            val width = maxOf(options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 360) - 106, 100) * dp
            val height = 16 * dp
            val playing = state["playing"] == true
            var position = number("position")
            if (playing) position += (System.currentTimeMillis() - number("savedAt")) * number("speed") / 1000
            val length = number("length")
            val played = if (length > 0) (position.toFloat() / length).coerceIn(0f, 1f) else 0f

            val bitmap = Bitmap.createBitmap(width.toInt(), height.toInt(), Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bitmap)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG)
            val radius = 5 * dp
            val middle = height / 2
            val knob = radius + (width - 2 * radius) * played

            paint.strokeWidth = 2 * dp
            paint.color = 0xFF3D3D3D.toInt()
            canvas.drawLine(knob, middle, width - radius, middle, paint)
            paint.color = 0xFFFFFFFF.toInt()
            canvas.drawLine(radius, middle, knob, middle, paint)

            // Three layered swells that shrink to nothing before reaching the dot
            val time = (System.currentTimeMillis() % 1_000_000L) / 1000.0
            val end = knob - radius
            if (playing && end > radius) {
                // color, height in dp, width of the humps, speed (negative flows the other way)
                val layers = listOf(
                    Wave(0xFF5C5C5C.toInt(), 8.0, 13.0, 2.6),
                    Wave(0xFF9E9E9E.toInt(), 6.5, 9.0, -3.4),
                    Wave(0xFFE0E0E0.toInt(), 4.5, 7.0, 4.3)
                )
                for (layer in layers) {
                    paint.color = layer.color
                    val wave = Path()
                    wave.moveTo(radius, middle)
                    var x = radius
                    while (x < end) {
                        val edge = minOf(1f, (x - radius) / (16 * dp), (end - x) / (24 * dp))
                        val swell = 0.55 + 0.27 * Math.sin(x / (layer.spread * dp) - time * layer.speed) +
                            0.18 * Math.sin(x / (layer.spread * 0.55 * dp) + time * layer.speed * 1.4)
                        wave.lineTo(x, middle - (layer.height * dp * edge * swell).toFloat())
                        x += dp
                    }
                    wave.lineTo(end, middle)
                    wave.close()
                    canvas.drawPath(wave, paint)
                }
            }
            // White ring with a black center
            paint.color = 0xFFFFFFFF.toInt()
            canvas.drawCircle(knob, middle, radius, paint)
            paint.color = 0xFF161616.toInt()
            canvas.drawCircle(knob, middle, radius - 1.5f * dp, paint)
            return bitmap
        }
    }

    private fun round(source: Bitmap): Bitmap {
        val out = Bitmap.createBitmap(256, 256, Bitmap.Config.ARGB_8888)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        paint.shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        Canvas(out).drawRoundRect(0f, 0f, 256f, 256f, 55f, 55f, paint)
        return out
    }

    // Shrinks the cover so it fits within widget memory limits
    private fun load(context: Context, uri: Uri): Bitmap? = try {
        context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it) }
            ?.let { round(Bitmap.createScaledBitmap(it, 256, 256, true)) }
    } catch (e: Exception) { null }
}
