package id.catatuang.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * Widget layar utama "+ Catat". Menekannya membuka aplikasi langsung
 * di lembar catatan baru.
 */
class WidgetCatat : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val bukaCatat = Intent(context, MainActivity::class.java).apply {
            action = ACTION_CATAT
            putExtra(MainActivity.EXTRA_AKSI, MainActivity.AKSI_CATAT)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingCatat = PendingIntent.getActivity(
            context,
            1,
            bukaCatat,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val bukaAplikasi = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        val pendingAplikasi = PendingIntent.getActivity(
            context,
            2,
            bukaAplikasi,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        for (id in appWidgetIds) {
            val tampilan = RemoteViews(context.packageName, R.layout.widget_catat)
            tampilan.setOnClickPendingIntent(R.id.widget_akar, pendingAplikasi)
            tampilan.setOnClickPendingIntent(R.id.widget_tombol_catat, pendingCatat)
            appWidgetManager.updateAppWidget(id, tampilan)
        }
    }

    companion object {
        const val ACTION_CATAT = "id.catatuang.app.CATAT"
    }
}
