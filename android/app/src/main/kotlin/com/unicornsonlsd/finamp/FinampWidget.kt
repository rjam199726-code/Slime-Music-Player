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
import android.util.TypedValue
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Shader
import android.os.Build
import android.util.TypedValue
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Shader
import android.os.Build
import android.util.TypedValue
import android.net.Uri
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat
import es.antonborri.home_widget.HomeWidgetPlugin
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
        views.setViewVisibility(R.id.wave, if (playing) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.still, if (playing) View.GONE else View.VISIBLE)
        views.setProgressBar(R.id.remaining, 1000, 1000 - data.getInt("played", 0), false)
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
        ids.forEach {
            if (Build.VERSION.SDK_INT >= 31) {
                // Track width = widget width minus padding, art and gap
                val track = manager.getAppWidgetOptions(it).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 360) - 106
                val x = (track - 10) * data.getInt("played", 0) / 1000f
                views.setViewLayoutMargin(R.id.knob, RemoteViews.MARGIN_START, x, TypedValue.COMPLEX_UNIT_DIP)
            }
            manager.updateAppWidget(it, views)
        }
    }

    private fun mode(context: Context, action: String): PendingIntent {
        val intent = Intent(context, FinampWidget::class.java).setAction(action)
        return PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action != SHUFFLE && action != REPEAT) return super.onReceive(context, intent)
        val data = HomeWidgetPlugin.getData(context)
        val pending = goAsync()
        val app = context.applicationContext
        var browser: MediaBrowserCompat? = null
        val callback = object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() {
                val controls = MediaControllerCompat(app, browser!!.sessionToken).transportControls
                if (action == SHUFFLE) {
                    controls.setShuffleMode(if (data.getBoolean("shuffle", false)) PlaybackStateCompat.SHUFFLE_MODE_NONE else PlaybackStateCompat.SHUFFLE_MODE_ALL)
                } else {
                    // off -> all -> one -> off
                    controls.setRepeatMode(when (data.getInt("repeat", 0)) {
                        0 -> PlaybackStateCompat.REPEAT_MODE_ALL
                        1 -> PlaybackStateCompat.REPEAT_MODE_ONE
                        else -> PlaybackStateCompat.REPEAT_MODE_NONE
                    })
                }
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

    private fun round(source: Bitmap): Bitmap {
        val out = Bitmap.createBitmap(256, 256, Bitmap.Config.ARGB_8888)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        paint.shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        Canvas(out).drawRoundRect(0f, 0f, 256f, 256f, 55f, 55f, paint)
        return out
    }

    private fun round(source: Bitmap): Bitmap {
        val out = Bitmap.createBitmap(256, 256, Bitmap.Config.ARGB_8888)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        paint.shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        Canvas(out).drawRoundRect(0f, 0f, 256f, 256f, 55f, 55f, paint)
        return out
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
