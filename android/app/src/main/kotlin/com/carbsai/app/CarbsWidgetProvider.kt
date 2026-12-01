package com.carbsai.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.NumberFormat
import java.time.LocalDate

/**
 * The home-screen widget: today's calories left and a camera button.
 *
 * Its figures are written by the app (`HomeWidgetBridge.publish`) whenever
 * the day changes. A snapshot from an earlier day is read as a fresh day —
 * nothing eaten, the whole target left — so the morning never opens on
 * yesterday's total. The comparison is with this phone's own date, the same
 * calendar the diary keeps.
 */
class CarbsWidgetProvider : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val today = LocalDate.now().toString()
    val fresh = widgetData.getString("day", null) == today
    val target = readInt(widgetData, "target")
    val eaten = if (fresh) readInt(widgetData, "eaten") else 0
    val meals = if (fresh) readInt(widgetData, "meals") else 0
    val numbers = NumberFormat.getIntegerInstance()

    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.carbs_widget)
      if (target > 0) {
        views.setTextViewText(R.id.widget_left, numbers.format(maxOf(target - eaten, 0)))
        // The app writes these in its own language (WidgetSnapshot.labels);
        // English when it has not yet.
        views.setTextViewText(
            R.id.widget_caption,
            widgetData.getString("label_caption", null)
                ?: "kcal left of ${numbers.format(target)}")
        val none = widgetData.getString("label_none", null) ?: "Nothing logged yet"
        views.setTextViewText(
            R.id.widget_meals,
            when {
              meals == 0 -> none
              fresh -> widgetData.getString("label_meals", null) ?: "$meals meals today"
              else -> none
            },
        )
      } else {
        // Installed before the app has run once: no target to show.
        views.setTextViewText(R.id.widget_left, "Carbs AI")
        views.setTextViewText(
            R.id.widget_caption,
            widgetData.getString("label_start", null) ?: "Open the app to start")
        views.setTextViewText(R.id.widget_meals, "")
      }
      views.setOnClickPendingIntent(
          R.id.widget_root,
          HomeWidgetLaunchIntent.getActivity(
              context, MainActivity::class.java, Uri.parse("carbsai://widget/open?homeWidget")),
      )
      views.setOnClickPendingIntent(
          R.id.widget_snap,
          HomeWidgetLaunchIntent.getActivity(
              context, MainActivity::class.java, Uri.parse("carbsai://widget/snap?homeWidget")),
      )
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  /** Flutter writes Dart ints as Long; read either. */
  private fun readInt(prefs: SharedPreferences, key: String): Int =
      when (val value = prefs.all[key]) {
        is Int -> value
        is Long -> value.toInt()
        is String -> value.toIntOrNull() ?: 0
        else -> 0
      }
}
