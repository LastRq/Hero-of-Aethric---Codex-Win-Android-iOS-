package com.lastresources.last_resources

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.floor

/**
 * Native Android Home-Screen Widget (3x1 compact / 3x2 expanded) with
 * autonomous 35-day Celestial Tower floor calculation so the widget stays
 * accurate even when the Flutter app is closed.
 */
class LastResourcesWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minHeight = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT) ?: 50
            updateAppWidget(context, appWidgetManager, appWidgetId, minHeight >= 90)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val minHeight = newOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)
        updateAppWidget(context, appWidgetManager, appWidgetId, minHeight >= 90)
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    }

    companion object {
        private val BASE_FLOORS = intArrayOf(35, 30, 25, 20, 15)
        private val TOWER_NAMES = arrayOf(
            "Torre de Selene",
            "Torre de Eos",
            "Torre de Oceanus",
            "Torre de Themis",
            "Torre de Prometheus"
        )
        private const val MINUTES_35_DAYS = 35.0 * 24.0 * 60.0

        private fun computeHighestTower(): Pair<String, Int> {
            val baseCal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
                set(2023, Calendar.DECEMBER, 7, 0, 0, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val nowMs = System.currentTimeMillis()
            val diffMs = nowMs - baseCal.timeInMillis
            var minutes = (abs(diffMs).toDouble() / 60000.0) % MINUTES_35_DAYS
            if (diffMs < 0) minutes = MINUTES_35_DAYS - minutes

            val day = floor(minutes / 1440.0).toInt()
            val hour = floor((minutes - day * 1440.0) / 60.0).toInt()
            val minute = floor(minutes - day * 1440.0 - hour * 60.0).toInt()

            var point = 0
            if (hour > 0) point++
            if (hour > 4) point++
            if (hour > 9) point++
            if (hour > 14) point += 2
            if (hour == 15 && minute <= 35) point--
            if (hour > 19) point++

            var bestName = TOWER_NAMES[0]
            var bestFloor = 15
            for (i in BASE_FLOORS.indices) {
                val raw = ((abs(BASE_FLOORS[i] - 15 + day * 6) + point) % 35) + 15
                val floorVal = if (raw >= 48 || (raw == 15 && !(day % 35 == 0 && hour == 0))) 50 else raw
                if (floorVal > bestFloor) {
                    bestFloor = floorVal
                    bestName = TOWER_NAMES[i]
                }
            }
            return Pair(bestName, bestFloor)
        }

        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            isExpanded: Boolean
        ) {
            val prefs = HomeWidgetPlugin.getData(context)
            val (autoTowerName, autoTowerFloor) = computeHighestTower()

            val towerName = autoTowerName
            val towerFloor = autoTowerFloor
            val towerTime = if (towerFloor >= 50) "¡Activa en 50F!" else prefs.getString("tower_time", "Creciendo...") ?: "Creciendo..."

            val matActive = prefs.getBoolean("mat_active", false)
            val matName = prefs.getString("mat_name", "Sin recordatorios") ?: "Sin recordatorios"
            val matGuild = prefs.getString("mat_guild", "Toca un material en la app") ?: ""
            val matTime = prefs.getString("mat_time", "--") ?: "--"

            val views = RemoteViews(context.packageName, R.layout.widget_lastresources)
            views.setTextViewText(R.id.widget_tower_name, towerName)
            views.setTextViewText(R.id.widget_tower_detail, "Torre con mayor piso")
            views.setTextViewText(R.id.widget_tower_floor_badge, "Piso $towerFloor/50")
            views.setTextViewText(R.id.widget_tower_time, towerTime)

            if (isExpanded) {
                views.setViewVisibility(R.id.widget_divider, View.VISIBLE)
                views.setViewVisibility(R.id.widget_material_section, View.VISIBLE)
                if (matActive) {
                    views.setTextViewText(R.id.widget_material_title, matName)
                    views.setTextViewText(R.id.widget_material_guild, matGuild)
                    views.setTextViewText(R.id.widget_material_time, matTime)
                } else {
                    views.setTextViewText(R.id.widget_material_title, "Sin recordatorio activo")
                    views.setTextViewText(R.id.widget_material_guild, "Toca un material en la app para programar")
                    views.setTextViewText(R.id.widget_material_time, "--")
                }
            } else {
                views.setViewVisibility(R.id.widget_divider, View.GONE)
                views.setViewVisibility(R.id.widget_material_section, View.GONE)
            }

            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
