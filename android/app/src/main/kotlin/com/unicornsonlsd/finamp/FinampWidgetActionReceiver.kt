package com.unicornsonlsd.finamp

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat
import com.ryanheise.audioservice.AudioService

/** Routes widget taps to Finamp's existing media session. */
class FinampWidgetActionReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_PLAY_PAUSE = "com.unicornsonlsd.finamp.widget.PLAY_PAUSE"
        const val ACTION_PREVIOUS = "com.unicornsonlsd.finamp.widget.PREVIOUS"
        const val ACTION_NEXT = "com.unicornsonlsd.finamp.widget.NEXT"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val pendingResult = goAsync()
        val appContext = context.applicationContext
        lateinit var browser: MediaBrowserCompat

        val callback = object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() {
                try {
                    val controller = MediaControllerCompat(appContext, browser.sessionToken)
                    when (intent.action) {
                        ACTION_PLAY_PAUSE -> {
                            if (controller.playbackState?.state == PlaybackStateCompat.STATE_PLAYING) {
                                controller.transportControls.pause()
                            } else {
                                controller.transportControls.play()
                            }
                        }
                        ACTION_PREVIOUS -> controller.transportControls.skipToPrevious()
                        ACTION_NEXT -> controller.transportControls.skipToNext()
                    }
                } catch (_: Exception) {
                    // The widget remains usable even if the playback service is unavailable.
                } finally {
                    browser.disconnect()
                    pendingResult.finish()
                }
            }

            override fun onConnectionFailed() {
                pendingResult.finish()
            }
        }

        browser = MediaBrowserCompat(
            appContext,
            ComponentName(appContext, AudioService::class.java),
            callback,
            null
        )
        try {
            browser.connect()
        } catch (_: Exception) {
            pendingResult.finish()
        }
    }
}
