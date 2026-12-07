package com.huzur.huzur

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Günün ayeti / hadisi. Veriyi lib/services/widget_service.dart yazar. */
class VerseWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val label = widgetData.getString("verse_label", null) ?: "GÜNÜN AYETİ"
        val arabic = widgetData.getString("verse_arabic", "") ?: ""
        val text = widgetData.getString("verse_text", null)
            ?: "İçeriğin gelmesi için uygulamayı bir kez açın."
        val ref = widgetData.getString("verse_ref", "") ?: ""

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.verse_widget)
            views.setTextViewText(R.id.label, label)
            views.setTextViewText(R.id.ref, ref)
            views.setTextViewText(R.id.arabic, arabic)
            views.setViewVisibility(R.id.arabic, if (arabic.isEmpty()) View.GONE else View.VISIBLE)
            views.setTextViewText(R.id.text, text)
            views.setOnClickPendingIntent(
                R.id.root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
