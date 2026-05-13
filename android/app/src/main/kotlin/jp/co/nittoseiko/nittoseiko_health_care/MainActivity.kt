package jp.co.nittoseiko.nittoseiko_health_care

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val CHANNEL = "com.nittoseiko.health/steps_service"
    private val APP_LINKS_CHANNEL = "com.nittoseiko.health/app_links"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_START
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
                        result.success(true)
                    }
                    "stop" -> {
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_STOP
                        }
                        startService(i)
                        result.success(true)
                    }
                    "setGoal" -> {
                        val goal = (call.argument<Int>("goal") ?: 10000)
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_SET_GOAL
                            putExtra(StepTrackerService.EXTRA_GOAL, goal)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
                        result.success(true)
                    }
                    "setThresholds" -> {
                        val minSteps = (call.argument<Int>("minSteps") ?: 30).toLong()
                        val minMinutes = (call.argument<Int>("minMinutes") ?: 1)
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_SET_THRESHOLDS
                            putExtra(StepTrackerService.EXTRA_MIN_STEPS, minSteps)
                            putExtra(StepTrackerService.EXTRA_MIN_MINUTES, minMinutes)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
                        result.success(true)
                    }
                    "setForceReadOnly" -> {
                        val value = call.argument<Boolean>("value") ?: true
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_SET_MODE
                            putExtra(StepTrackerService.EXTRA_FORCE_RO, value)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
                        result.success(true)
                    }
                    // NEW: force-flush pending sample into local DB
                    "flush" -> {
                        val i = Intent(this, StepTrackerService::class.java).apply {
                            action = StepTrackerService.ACTION_FLUSH
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
                        result.success(true)
                    }
                    "getToday" -> {
                        val p = getSharedPreferences("step_tracker_prefs", MODE_PRIVATE)
                        val today = p.getInt("last_today_steps", 0)
                        result.success(today)
                    }
                    "getDayTotal" -> {
                        val ymd = call.argument<String>("ymd")
                        val p = getSharedPreferences("step_tracker_prefs", MODE_PRIVATE)
                        if (ymd == null || ymd.isBlank()) {
                            val today = p.getInt("last_today_steps", 0)
                            result.success(today)
                        } else {
                            val db = StepLogDb(this)
                            result.success(db.getDayTotal(ymd))
                        }
                    }
                    "getDayLog" -> {
                        val ymd = call.argument<String>("ymd") ?: ""
                        val db = StepLogDb(this)
                        val list = db.getDayLog(ymd)
                        val out = list.map { pair ->
                            mapOf("ts" to pair.first, "delta" to pair.second)
                        }
                        result.success(out)
                    }
                    "getRecentDays" -> {
                        val days = call.argument<Int>("days") ?: 2
                        val db = StepLogDb(this)
                        val m = db.getRecentTotals(days)
                        result.success(m)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_LINKS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openOpenByDefaultSettings" -> {
                        try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                Intent(Settings.ACTION_APP_OPEN_BY_DEFAULT_SETTINGS).apply {
                                    data = Uri.parse("package:$packageName")
                                }
                            } else {
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.parse("package:$packageName")
                                }
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (t: Throwable) {
                            result.error("err", t.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // power & alarms channels unchanged …
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nittoseiko.health/power")
            .setMethodCallHandler { call, result ->
                if (call.method == "requestIgnore") {
                    try {
                        val pm = getSystemService(android.os.PowerManager::class.java)
                        val pkg = packageName
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            if (!pm.isIgnoringBatteryOptimizations(pkg)) {
                                val i = Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                                    .setData(android.net.Uri.parse("package:$pkg"))
                                startActivity(i)
                            }
                        }
                        result.success(true)
                    } catch (t: Throwable) {
                        result.error("err", t.message, null)
                    }
                } else result.notImplemented()
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nittoseiko.health/alarms")
            .setMethodCallHandler { call, result ->
                if (call.method == "requestExactAlarm") {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val am = getSystemService(android.app.AlarmManager::class.java)
                            if (!am.canScheduleExactAlarms()) {
                                val i = Intent(android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
                                    .setData(android.net.Uri.parse("package:$packageName"))
                                startActivity(i)
                            }
                        }
                        result.success(true)
                    } catch (t: Throwable) {
                        result.error("err", t.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}