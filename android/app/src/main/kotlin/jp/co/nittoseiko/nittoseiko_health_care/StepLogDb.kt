package jp.co.nittoseiko.nittoseiko_health_care

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import java.time.LocalDate
import java.time.format.DateTimeFormatter

class StepLogDb(context: Context) :
    SQLiteOpenHelper(context, "step_logs.db", null, 1) {

    companion object {
        private const val TBL = "logs"
        private val YMD_FMT: DateTimeFormatter = DateTimeFormatter.ISO_LOCAL_DATE
    }

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TBL(
              ymd   TEXT NOT NULL,
              ts    INTEGER NOT NULL,
              delta INTEGER NOT NULL
            )
            """.trimIndent()
        )
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_logs_ymd ON $TBL(ymd)")
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_logs_ymd_ts ON $TBL(ymd, ts)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // v1: no-op
    }

    fun insertSample(tsMillis: Long, ymd: String, delta: Int) {
        val v = ContentValues().apply {
            put("ymd", ymd)
            put("ts", tsMillis)
            put("delta", delta)
        }
        writableDatabase.insert(TBL, null, v)
    }

    fun getDayTotal(ymd: String): Int {
        val c = readableDatabase.rawQuery(
            "SELECT COALESCE(SUM(delta),0) FROM $TBL WHERE ymd=?",
            arrayOf(ymd)
        )
        c.use { return if (it.moveToFirst()) it.getInt(0) else 0 }
    }

    fun getDayLog(ymd: String): List<Pair<Long, Int>> {
        val out = ArrayList<Pair<Long, Int>>()
        val c = readableDatabase.rawQuery(
            "SELECT ts, delta FROM $TBL WHERE ymd=? ORDER BY ts ASC",
            arrayOf(ymd)
        )
        c.use {
            while (it.moveToNext()) out += it.getLong(0) to it.getInt(1)
        }
        return out
    }

    fun getRecentTotals(days: Int): Map<String, Int> {
        val end = LocalDate.now()
        val start = end.minusDays((days - 1).toLong())
        val startStr = start.format(YMD_FMT)
        val endStr = end.format(YMD_FMT)

        val c = readableDatabase.rawQuery(
            """
            SELECT ymd, COALESCE(SUM(delta),0) AS total
            FROM $TBL
            WHERE ymd >= ? AND ymd <= ?
            GROUP BY ymd
            """.trimIndent(),
            arrayOf(startStr, endStr)
        )
        val out = LinkedHashMap<String, Int>()
        c.use {
            while (it.moveToNext()) {
                out[it.getString(0)] = it.getInt(1)
            }
        }
        return out
    }

    fun pruneKeepLastDays(daysToKeep: Int = 10) {
        val cut = LocalDate.now().minusDays(daysToKeep.toLong()).format(YMD_FMT)
        writableDatabase.delete(TBL, "ymd < ?", arrayOf(cut))
    }
}
