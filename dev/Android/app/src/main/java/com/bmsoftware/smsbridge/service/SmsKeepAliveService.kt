package com.bmsoftware.smsbridge.service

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
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.bmsoftware.smsbridge.MainActivity
import com.bmsoftware.smsbridge.R
import com.bmsoftware.smsbridge.SmsBridgeApp

/**
 * Servicio en primer plano que mantiene vivo el proceso mientras la app está activada.
 *
 * El SMS lo sigue recibiendo [com.bmsoftware.smsbridge.receiver.SmsReceiver]; este servicio
 * no lee nada. Su función es que Android y el fabricante traten la app como "en uso":
 * no matan el proceso al cerrarla desde recientes, no la mandan al bucket restringido
 * y los trabajos de envío salen sin esperas largas.
 */
class SmsKeepAliveService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val app = applicationContext as SmsBridgeApp
        // Si se desactivó mientras el sistema lo reiniciaba, no se queda colgado.
        if (!app.container.settingsRepository.isEnabled()) {
            stopSelf()
            return START_NOT_STICKY
        }

        ServiceCompat.startForeground(
            this,
            NOTIFICATION_ID,
            buildNotification(),
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                ServiceInfo.FOREGROUND_SERVICE_TYPE_REMOTE_MESSAGING
            } else {
                0
            },
        )
        // Si Android mata el proceso por memoria, lo vuelve a crear en cuanto puede.
        return START_STICKY
    }

    private fun buildNotification(): Notification {
        createChannel(this)
        val openApp = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_bus)
            .setColor(ContextCompat.getColor(this, R.color.notification_accent))
            .setContentTitle(getString(R.string.service_notification_title))
            .setContentText(getString(R.string.service_notification_text))
            .setContentIntent(openApp)
            .setOngoing(true)
            // MIN: sin ícono en la barra de estado (Android 7 y anteriores no tienen canales).
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    companion object {
        /**
         * Canal con importancia mínima: la notificación solo se ve al bajar la cortina,
         * sin ícono en la barra de estado. Android no deja cambiar la importancia de un
         * canal ya creado, por eso es un ID nuevo y el anterior se borra.
         */
        private const val CHANNEL_ID = "sms_bridge_service_silent"
        private const val OLD_CHANNEL_ID = "sms_bridge_service"
        private const val NOTIFICATION_ID = 1

        /**
         * Arranca el servicio. Desde segundo plano Android puede negarlo (Android 12+) si la
         * app no está exenta; en ese caso se ignora y se reintenta la próxima vez que nazca
         * el proceso. Quitar la optimización de batería exime de esa restricción.
         */
        fun start(context: Context) {
            try {
                ContextCompat.startForegroundService(
                    context,
                    Intent(context, SmsKeepAliveService::class.java),
                )
            } catch (e: IllegalStateException) {
                // ForegroundServiceStartNotAllowedException hereda de IllegalStateException.
            } catch (e: SecurityException) {
                // Falta algún permiso de servicio en primer plano.
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, SmsKeepAliveService::class.java))
        }

        private fun createChannel(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val manager = context.getSystemService(NotificationManager::class.java)
            if (manager.getNotificationChannel(OLD_CHANNEL_ID) != null) {
                try {
                    manager.deleteNotificationChannel(OLD_CHANNEL_ID)
                } catch (e: SecurityException) {
                    // El servicio aún usa el canal viejo; se borrará en el próximo arranque.
                }
            }
            if (manager.getNotificationChannel(CHANNEL_ID) != null) return
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.service_channel_name),
                    NotificationManager.IMPORTANCE_MIN,
                ).apply { setShowBadge(false) }
            )
        }
    }
}
