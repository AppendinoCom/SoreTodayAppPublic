package com.techcloud.soretoday

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Keeps the app running through a rest with the screen off, so its own
 * countdown beeps reach the lifter on a locked phone.
 *
 * Started by the app (in front) when a rest begins with the timer's sound
 * on, stopped the moment the rest ends or is skipped. While it runs it
 * shows an ongoing, silent notification counting the rest down and holds
 * a partial wake lock, which also lapses on its own a minute after the
 * rest should have ended. Type mediaPlayback: it is there for the audible
 * timer cues the app plays.
 */
class RestKeepAwakeService : Service() {
    companion object {
        private const val CHANNEL_ID = "rest_running"
        private const val NOTIFICATION_ID = 4002
        private const val EXTRA_UNTIL = "until"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_BODY = "body"
        private const val SLACK_MS = 60_000L

        /** The running service, updated in place when the rest changes. */
        private var running: RestKeepAwakeService? = null

        /** Starts the hold, or moves it to [until]. Whether it holds. */
        fun hold(context: Context, until: Long, title: String, body: String): Boolean {
            running?.let {
                it.show(until, title, body)
                return true
            }
            val intent = Intent(context, RestKeepAwakeService::class.java)
                .putExtra(EXTRA_UNTIL, until)
                .putExtra(EXTRA_TITLE, title)
                .putExtra(EXTRA_BODY, body)
            return try {
                context.startForegroundService(intent)
                true
            } catch (error: Exception) {
                // Not allowed from the background on Android 12+, for one.
                false
            }
        }

        fun release(context: Context) {
            context.stopService(Intent(context, RestKeepAwakeService::class.java))
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val until = intent?.getLongExtra(EXTRA_UNTIL, 0L) ?: 0L
        val notification = notification(
            until,
            intent?.getStringExtra(EXTRA_TITLE) ?: "",
            intent?.getStringExtra(EXTRA_BODY) ?: "",
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        if (until <= 0L) {
            stopSelf()
            return START_NOT_STICKY
        }
        running = this
        holdWakeLock(until)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        running = null
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    private fun show(until: Long, title: String, body: String) {
        getSystemService(NotificationManager::class.java)
            .notify(NOTIFICATION_ID, notification(until, title, body))
        holdWakeLock(until)
    }

    private fun holdWakeLock(until: Long) {
        wakeLock?.let { if (it.isHeld) it.release() }
        val power = getSystemService(PowerManager::class.java)
        val timeout = maxOf(until - System.currentTimeMillis(), 0L) + SLACK_MS
        wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "SoreToday:rest")
            .apply { acquire(timeout) }
    }

    private fun notification(until: Long, title: String, body: String): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    title,
                    NotificationManager.IMPORTANCE_LOW,
                ).apply { setSound(null, null) },
            )
        }
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE)
        }
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_STOPWATCH)
            .setShowWhen(true)
            .setWhen(until)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .build()
    }
}
