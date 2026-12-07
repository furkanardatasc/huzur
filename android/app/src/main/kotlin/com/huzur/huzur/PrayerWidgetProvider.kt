package com.huzur.huzur

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.os.SystemClock
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Sıradaki vakte canlı geri sayım + bugünün 6 vakti.
 * Veriyi Flutter tarafı (lib/services/widget_service.dart) "prayer_times" anahtarına
 * "İmsak|epochMillis;Güneş|epochMillis;..." biçiminde, bugün ve yarın için yazar.
 */
class PrayerWidgetProvider : HomeWidgetProvider() {

    private val nameIds = intArrayOf(R.id.n0, R.id.n1, R.id.n2, R.id.n3, R.id.n4, R.id.n5)
    private val timeIds = intArrayOf(R.id.t0, R.id.t1, R.id.t2, R.id.t3, R.id.t4, R.id.t5)

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val entries = (widgetData.getString("prayer_times", "") ?: "")
            .split(";")
            .mapNotNull { item ->
                val p = item.split("|")
                val t = p.getOrNull(1)?.toLongOrNull()
                if (p.size == 2 && t != null) p[0] to t else null
            }
        val now = System.currentTimeMillis()
        val next = entries.firstOrNull { it.second > now }
        val today = entries.filter { sameDay(it.second, now) }.take(6)
        val hm = SimpleDateFormat("HH:mm", Locale("tr", "TR"))

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget)
            if (next == null) {
                views.setTextViewText(R.id.next_name, "Vakitler için uygulamayı açın")
                views.setTextViewText(R.id.next_at, "")
                views.setChronometer(R.id.countdown, SystemClock.elapsedRealtime(), "--:--", false)
            } else {
                views.setTextViewText(R.id.next_name, "Sıradaki · ${next.first}")
                views.setTextViewText(R.id.next_at, "${hm.format(Date(next.second))}'de")
                val base = SystemClock.elapsedRealtime() + (next.second - now)
                views.setChronometerCountDown(R.id.countdown, true)
                views.setChronometer(R.id.countdown, base, null, true)
            }
            for (i in 0 until 6) {
                val e = today.getOrNull(i)
                views.setTextViewText(nameIds[i], e?.first ?: "")
                views.setTextViewText(timeIds[i], e?.let { hm.format(Date(it.second)) } ?: "")
                val color = if (e != null && e == next) Color.parseColor("#E9C46A") else Color.WHITE
                views.setTextColor(timeIds[i], color)
            }
            views.setOnClickPendingIntent(
                R.id.root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
        next?.let { scheduleRefresh(context, it.second + 1000) }
    }

    private fun sameDay(a: Long, b: Long): Boolean {
        val ca = Calendar.getInstance().apply { timeInMillis = a }
        val cb = Calendar.getInstance().apply { timeInMillis = b }
        return ca.get(Calendar.YEAR) == cb.get(Calendar.YEAR) &&
            ca.get(Calendar.DAY_OF_YEAR) == cb.get(Calendar.DAY_OF_YEAR)
    }

    /** Vakit geçince widget'ı kendiliğinden yenile (özel izin gerektirmez). */
    private fun scheduleRefresh(context: Context, at: Long) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
        val intent = Intent(context, PrayerWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        }
        val pi = PendingIntent.getBroadcast(
            context, 7001, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarm.setAndAllowWhileIdle(AlarmManager.RTC, at, pi)
    }
}
