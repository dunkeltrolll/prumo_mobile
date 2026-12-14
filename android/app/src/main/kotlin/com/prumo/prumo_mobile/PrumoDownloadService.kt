package com.prumo.prumo_mobile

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
import androidx.core.app.NotificationCompat

/**
 * Serviço em primeiro plano (`dataSync`) dedicado exclusivamente aos downloads
 * da Etapa 6 Parte 2, completamente isolado do `AudioService` (`mediaPlayback`).
 *
 * Mantém o processo vivo enquanto o Dart baixa a faixa com a tela bloqueada e
 * implementa `onTimeout` (obrigatório no Android 15+) para encerrar com
 * segurança sem crash caso o limite de 6h/24h de `dataSync` seja atingido.
 */
class PrumoDownloadService : Service() {
    companion object {
        const val CHANNEL_ID = "com.prumo.prumo_mobile.channel.downloads"
        const val NOTIFICATION_ID = 4207
        const val ACTION_START_OR_UPDATE = "com.prumo.prumo_mobile.DOWNLOAD_UPDATE"
        const val ACTION_STOP = "com.prumo.prumo_mobile.DOWNLOAD_STOP"
        const val EXTRA_TITLE = "title"
        const val EXTRA_PROGRESS = "progress"

        @Volatile
        var onTimeoutCallback: (() -> Unit)? = null
    }

    private var isForeground = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopForegroundCompat()
                stopSelf()
                return START_NOT_STICKY
            }
            else -> {
                val title = intent?.getStringExtra(EXTRA_TITLE) ?: "Baixando música..."
                val progress = intent?.getIntExtra(EXTRA_PROGRESS, -1) ?: -1
                val notification = buildNotification(title, progress)
                if (!isForeground) {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            startForeground(
                                NOTIFICATION_ID,
                                notification,
                                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                            )
                        } else {
                            startForeground(NOTIFICATION_ID, notification)
                        }
                        isForeground = true
                    } catch (_: Exception) {
                        // ForegroundServiceStartNotAllowedException ou restrição do SO.
                        stopSelf()
                    }
                } else {
                    try {
                        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                        nm?.notify(NOTIFICATION_ID, notification)
                    } catch (_: Exception) {}
                }
            }
        }
        return START_NOT_STICKY
    }

    override fun onTimeout(startId: Int, fgsType: Int) {
        // Android 15+: encerra de forma limpa antes que o sistema lance RemoteServiceException.
        onTimeoutCallback?.invoke()
        stopForegroundCompat()
        stopSelf(startId)
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // Se o usuário deslizar o app para fora dos recentes, encerra o serviço
        // de forma limpa; a fila fica salva no SQLite para retomar ao reabrir.
        stopForegroundCompat()
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }

    private fun stopForegroundCompat() {
        if (isForeground) {
            try {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } catch (_: Exception) {}
            isForeground = false
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        if (nm.getNotificationChannel(CHANNEL_ID) != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Downloads",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Progresso dos downloads de músicas do Prumo"
            setShowBadge(false)
        }
        nm.createNotificationChannel(channel)
    }

    private fun buildNotification(title: String, progress: Int): Notification {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pi = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_prumo)
            .setContentTitle("Baixando música")
            .setContentText(title)
            .setContentIntent(pi)
            .setOnlyAlertOnce(true)
            .setOngoing(true)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

        if (progress in 0..100) {
            builder.setProgress(100, progress, false)
        } else {
            builder.setProgress(0, 0, true)
        }
        return builder.build()
    }
}
