package com.unicornsonlsd.finamp

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.net.Uri
import android.os.SystemClock
import android.util.Log
import android.widget.RemoteViews
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat
import com.ryanheise.audioservice.AudioService

/**
 * Home-screen player widget backed by Finamp's existing AudioService media session.
 * The widget does not create or own a second player.
 */
class FinampWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val TAG = "FinampWidget"
        private var browser: MediaBrowserCompat? = null
        private var controller: MediaControllerCompat? = null

        fun connect(context: Context) {
            if (browser?.isConnected == true) {
                updateAll(context)
                return
            }
            if (browser != null) return

            val appContext = context.applicationContext
            browser = MediaBrowserCompat(
                appContext,
                ComponentName(appContext, AudioService::class.java),
                object : MediaBrowserCompat.ConnectionCallback() {
                    override fun onConnected() {
                        try {
                            val connectedBrowser = browser ?: return
                            controller = MediaControllerCompat(appContext, connectedBrowser.sessionToken)
                            controller?.registerCallback(object : MediaControllerCompat.Callback() {
                                override fun onMetadataChanged(metadata: MediaMetadataCompat?) {
                                    updateAll(appContext)
                                }

                                override fun onPlaybackStateChanged(state: PlaybackStateCompat?) {
                                    updateAll(appContext)
                                }

                                override fun onSessionDestroyed() {
                                    controller = null
                                    updateAll(appContext)
                                }
                            })
                            updateAll(appContext)
                        } catch (e: Exception) {
                            Log.e(TAG, "Unable to attach to Finamp media session", e)
                        }
                    }

                    override fun onConnectionSuspended() {
                        controller = null
                        browser = null
                    }

                    override fun onConnectionFailed() {
                        controller = null
                        browser = null
                    }
                },
                null
            )
            try {
                browser?.connect()
            } catch (e: Exception) {
                Log.e(TAG, "Unable to connect to Finamp AudioService", e)
                browser = null
            }
        }

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, FinampWidgetProvider::class.java))
            ids.forEach { id -> updateOne(context, manager, id) }
        }

        private fun updateOne(context: Context, manager: AppWidgetManager, widgetId: Int) {
            val options = manager.getAppWidgetOptions(widgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val expanded = minWidth >= 250
            val layout = if (expanded) R.layout.widget_finamp_expanded else R.layout.widget_finamp_compact
            val views = RemoteViews(context.packageName, layout)
            val metadata = controller?.metadata
            val state = controller?.playbackState

            views.setTextViewText(
                R.id.widget_title,
                metadata?.getString(MediaMetadataCompat.METADATA_KEY_TITLE)?.takeIf { it.isNotBlank() } ?: "Finamp"
            )
            views.setTextViewText(
                R.id.widget_artist,
                metadata?.getString(MediaMetadataCompat.METADATA_KEY_ARTIST)?.takeIf { it.isNotBlank() } ?: "Nothing playing"
            )

            val duration = (metadata?.getLong(MediaMetadataCompat.METADATA_KEY_DURATION) ?: 0L).coerceAtLeast(0L)
            var position = (state?.position ?: 0L).coerceAtLeast(0L)
            if (state?.state == PlaybackStateCompat.STATE_PLAYING && state.lastPositionUpdateTime > 0L) {
                position += (SystemClock.elapsedRealtime() - state.lastPositionUpdateTime).coerceAtLeast(0L)
            }
            if (duration > 0L) {
                views.setProgressBar(
                    R.id.widget_progress,
                    duration.coerceAtMost(Int.MAX_VALUE.toLong()).toInt(),
                    position.coerceAtMost(duration).coerceAtMost(Int.MAX_VALUE.toLong()).toInt(),
                    false
                )
            } else {
                views.setProgressBar(R.id.widget_progress, 100, 0, false)
            }

            val playing = state?.state == PlaybackStateCompat.STATE_PLAYING ||
                state?.state == PlaybackStateCompat.STATE_BUFFERING
            views.setImageViewResource(
                R.id.widget_play_pause,
                if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
            )

            val art = loadArtwork(context, metadata)
            if (art != null) {
                views.setImageViewBitmap(R.id.widget_artwork, art)
            } else {
                views.setImageViewResource(R.id.widget_artwork, R.mipmap.ic_launcher)
            }

            setAction(context, views, R.id.widget_previous, FinampWidgetActionReceiver.ACTION_PREVIOUS, 1)
            setAction(context, views, R.id.widget_play_pause, FinampWidgetActionReceiver.ACTION_PLAY_PAUSE, 2)
            setAction(context, views, R.id.widget_next, FinampWidgetActionReceiver.ACTION_NEXT, 3)

            if (expanded) {
                val shuffleOn = controller?.shuffleMode == PlaybackStateCompat.SHUFFLE_MODE_ALL
                views.setImageViewResource(
                    R.id.widget_shuffle,
                    if (shuffleOn) R.drawable.baseline_shuffle_on_24 else R.drawable.baseline_shuffle_24
                )
                views.setInt(
                    R.id.widget_shuffle,
                    "setColorFilter",
                    if (shuffleOn) Color.WHITE else Color.GRAY
                )
                val repeatMode = controller?.repeatMode ?: PlaybackStateCompat.REPEAT_MODE_NONE
                views.setImageViewResource(
                    R.id.widget_repeat,
                    if (repeatMode == PlaybackStateCompat.REPEAT_MODE_ONE) R.drawable.widget_repeat_one
                    else R.drawable.widget_repeat
                )
                views.setInt(
                    R.id.widget_repeat,
                    "setColorFilter",
                    if (repeatMode == PlaybackStateCompat.REPEAT_MODE_NONE) Color.GRAY else Color.WHITE
                )
                val favoriteAction = state?.customActions?.firstOrNull { it.action == "toggleFavorite" }
                val favoriteIcon = favoriteAction?.icon ?: R.drawable.baseline_heart_24
                views.setImageViewResource(R.id.widget_favorite, favoriteIcon)
                views.setInt(
                    R.id.widget_favorite,
                    "setColorFilter",
                    if (favoriteIcon == R.drawable.baseline_heart_filled_24) Color.rgb(255, 90, 120) else Color.WHITE
                )
                setAction(context, views, R.id.widget_shuffle, FinampWidgetActionReceiver.ACTION_SHUFFLE, 5)
                setAction(context, views, R.id.widget_repeat, FinampWidgetActionReceiver.ACTION_REPEAT, 6)
                setAction(context, views, R.id.widget_favorite, FinampWidgetActionReceiver.ACTION_FAVORITE, 7)
            }

            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val launch = PendingIntent.getActivity(
                    context, 4, launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_artwork, launch)
                views.setOnClickPendingIntent(R.id.widget_title, launch)
                views.setOnClickPendingIntent(R.id.widget_artist, launch)
            }
            manager.updateAppWidget(widgetId, views)
        }

        private fun setAction(context: Context, views: RemoteViews, viewId: Int, action: String, requestCode: Int) {
            val intent = Intent(context, FinampWidgetActionReceiver::class.java).setAction(action)
            val pendingIntent = PendingIntent.getBroadcast(
                context, requestCode, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(viewId, pendingIntent)
        }

        private fun loadArtwork(context: Context, metadata: MediaMetadataCompat?): Bitmap? {
            if (metadata == null) return null
            try {
                metadata.getBitmap(MediaMetadataCompat.METADATA_KEY_ART)?.let { return it }
                metadata.getBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART)?.let { return it }
                val uriText = metadata.getString(MediaMetadataCompat.METADATA_KEY_ART_URI)
                    ?: metadata.getString(MediaMetadataCompat.METADATA_KEY_ALBUM_ART_URI)
                    ?: return null
                context.contentResolver.openInputStream(Uri.parse(uriText))?.use {
                    return BitmapFactory.decodeStream(it)
                }
            } catch (e: Exception) {
                Log.w(TAG, "Could not load current album artwork", e)
            }
            return null
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, appWidgetIds: IntArray) {
        connect(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: android.os.Bundle
    ) {
        updateAll(context)
    }
}
