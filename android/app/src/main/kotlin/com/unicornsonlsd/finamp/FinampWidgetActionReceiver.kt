package com.unicornsonlsd.finamp

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import androidx.media.MediaBrowserCompat
import androidx.media.session.MediaControllerCompat
import androidx.media.session.PlaybackStateCompat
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
        val browser = MediaBrowserCompat(
            appContext,
            ComponentName(appContext, AudioService::class.java),
            object : MediaBrowserCompat.ConnectionCallback() {
                override fun onConnected() {
                    try {
                        val controller = MediaControllerCompat(appContext, browserRef ?: return)
                    } catch (_: Exception) {
                        pendingResult.finish()
                    }
                }

                override fun onConnectionFailed() {
                    pendingResult.finish()
                }
            },
            null
        )
        // Keep the browser alive until the connection callback has dispatched the command.
        browserRef = browser
        browser.connect()
        actionIntent = intent
        resultRef = pendingResult
    }

    private var browserRef: MediaBrowserCompat? = null
    private var actionIntent: Intent? = null
    private var resultRef: BroadcastReceiver.PendingResult? = null
}
