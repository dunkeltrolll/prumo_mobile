package com.prumo.prumo_mobile

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.view.KeyEvent
import android.widget.RemoteViews
import java.io.File

/**
 * Widget nativo 4x1 da tela inicial do Android para o Prumo Mobile.
 * Exibe capa, título, artista e controles Anterior / Play-Pausa / Próximo.
 */
class PrumoWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val PREFS = "prumo_widget_state"
        private const val KEY_TITLE = "title"
        private const val KEY_ARTIST = "artist"
        private const val KEY_COVER = "cover"
        private const val KEY_PLAYING = "playing"

        fun updateState(
            context: Context,
            title: String,
            artist: String,
            coverPath: String?,
            isPlaying: Boolean,
        ) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString(KEY_TITLE, title)
                .putString(KEY_ARTIST, artist)
                .putString(KEY_COVER, coverPath ?: "")
                .putBoolean(KEY_PLAYING, isPlaying)
                .apply()

            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(
                ComponentName(context, PrumoWidgetProvider::class.java),
            )
            if (ids.isNotEmpty()) {
                for (id in ids) {
                    updateAppWidget(context, mgr, id)
                }
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val title = prefs.getString(KEY_TITLE, "Prumo") ?: "Prumo"
            val artist = prefs.getString(KEY_ARTIST, "Nada tocando") ?: "Nada tocando"
            val coverPath = prefs.getString(KEY_COVER, "") ?: ""
            val isPlaying = prefs.getBoolean(KEY_PLAYING, false)

            val views = RemoteViews(context.packageName, R.layout.prumo_widget)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_artist, artist)
            views.setImageViewResource(
                R.id.widget_play_pause,
                if (isPlaying) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play,
            )

            var setArt = false
            if (coverPath.isNotEmpty()) {
                val f = File(coverPath)
                if (f.exists()) {
                    try {
                        val opts = BitmapFactory.Options().apply { inSampleSize = 2 }
                        val bmp = BitmapFactory.decodeFile(f.absolutePath, opts)
                        if (bmp != null) {
                            views.setImageViewBitmap(R.id.widget_art, bmp)
                            setArt = true
                        }
                    } catch (_: Exception) {}
                }
            }
            if (!setArt) {
                views.setImageViewResource(R.id.widget_art, R.mipmap.ic_launcher)
            }

            // Toque no texto/capa abre o app.
            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val openPi = PendingIntent.getActivity(
                context,
                100,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_art, openPi)
            views.setOnClickPendingIntent(R.id.widget_text_area, openPi)

            // Botões de mídia enviados diretamente ao MediaButtonReceiver do audio_service.
            views.setOnClickPendingIntent(
                R.id.widget_prev,
                mediaButtonPendingIntent(context, KeyEvent.KEYCODE_MEDIA_PREVIOUS, 101),
            )
            views.setOnClickPendingIntent(
                R.id.widget_play_pause,
                mediaButtonPendingIntent(context, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE, 102),
            )
            views.setOnClickPendingIntent(
                R.id.widget_next,
                mediaButtonPendingIntent(context, KeyEvent.KEYCODE_MEDIA_NEXT, 103),
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun mediaButtonPendingIntent(
            context: Context,
            keyCode: Int,
            requestCode: Int,
        ): PendingIntent {
            val intent = Intent(Intent.ACTION_MEDIA_BUTTON).apply {
                component = ComponentName(
                    context,
                    "com.ryanheise.audioservice.MediaButtonReceiver",
                )
                putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
            }
            return PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }
}
