package jp.co.nittoseiko.nittoseiko_health_care

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager

class RestartReceiver : BroadcastReceiver() {

    companion object {
        private const val ACTION_RESTART = "jp.co.nittoseiko.nittoseiko_health_care.RESTART_SERVICE"

        private fun pending(context: Context, requestCode: Int): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                requestCode,
                Intent(context, RestartReceiver::class.java).apply { action = ACTION_RESTART },
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_CANCEL_CURRENT
            )

        private fun canUseExact(context: Context): Boolean {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                am.canScheduleExactAlarms()
            } else {
                true
            }
        }

        private fun setAlarmSafe(
            am: AlarmManager,
            type: Int,
            triggerAtMillis: Long,
            pi: PendingIntent,
            exact: Boolean
        ) {
            try {
                if (exact) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        am.setExactAndAllowWhileIdle(type, triggerAtMillis, pi)
                    } else {
                        am.setExact(type, triggerAtMillis, pi)
                    }
                } else {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        am.setAndAllowWhileIdle(type, triggerAtMillis, pi)
                    } else {
                        am.set(type, triggerAtMillis, pi)
                    }
                }
            } catch (_: Throwable) {
                try { am.set(type, triggerAtMillis, pi) } catch (_: Throwable) {}
            }
        }

        fun schedule(context: Context, delayMs: Long = 1_000L) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val now = System.currentTimeMillis()
            val elapsedNow = android.os.SystemClock.elapsedRealtime()
            val exactAllowed = canUseExact(context)

            val p0 = pending(context, 101)
            val t0 = elapsedNow + delayMs
            setAlarmSafe(am, AlarmManager.ELAPSED_REALTIME_WAKEUP, t0, p0, exactAllowed)

            val p1 = pending(context, 102)
            val t1 = now + (delayMs + 4_000L)
            setAlarmSafe(am, AlarmManager.RTC_WAKEUP, t1, p1, exactAllowed)
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != ACTION_RESTART) return

        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wl = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "ns:StepRestartWakelock"
        )
        try {
            wl.acquire(10_000L)

            val i = Intent(context, StepTrackerService::class.java).apply {
                action = StepTrackerService.ACTION_START
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(i)
            } else {
                context.startService(i)
            }
        } finally {
            if (wl.isHeld) wl.release()
        }
    }
}
