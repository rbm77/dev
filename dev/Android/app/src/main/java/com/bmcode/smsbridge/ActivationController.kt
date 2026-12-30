package com.bmcode.smsbridge

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import com.bmcode.smsbridge.data.PendingSmsRepository
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.domain.SmsDeviceLink
import com.bmcode.smsbridge.receiver.SmsReceiver
import com.bmcode.smsbridge.service.SmsKeepAliveService
import com.bmcode.smsbridge.work.SmsWorkScheduler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/**
 * Único punto que enciende o apaga la recepción y el envío.
 * Si [SettingsRepository.canSend] es false, la app no recibe, guarda ni envía nada.
 */
class ActivationController(
    private val context: Context,
    private val settingsRepository: SettingsRepository,
    private val pendingSmsRepository: PendingSmsRepository,
    private val scheduler: SmsWorkScheduler,
    private val appScope: CoroutineScope,
) {
    private val receiver = ComponentName(context, SmsReceiver::class.java)

    /**
     * El sistema detuvo el dispositivo con el que se envió.
     * Devuelve false si el teléfono ya tiene otra vinculación y no hay nada que detener.
     */
    fun onDeviceStopped(link: SmsDeviceLink): Boolean {
        if (!settingsRepository.markDeviceStopped(link)) return false
        sync()
        return true
    }

    /**
     * Alinea el receptor, la recuperación, el servicio y los SMS pendientes con el estado guardado.
     * Se llama después de cada cambio y al nacer el proceso (SMS, arranque del teléfono,
     * worker o apertura de la app). El estado ya está guardado, así que los workers que
     * aún corran no envían nada.
     */
    @Synchronized
    fun sync() {
        if (settingsRepository.canSend()) {
            setReceiverEnabled(true)
            scheduler.ensureOrphanRecovery()
            SmsKeepAliveService.start(context)
        } else {
            // Android deja de despertar la app para los SMS.
            setReceiverEnabled(false)
            SmsKeepAliveService.stop(context)
            scheduler.cancelAll()
            // Fuera del worker que recibió la detención, porque también queda cancelado.
            appScope.launch { pendingSmsRepository.deleteAll() }
        }
    }

    private fun setReceiverEnabled(enabled: Boolean) {
        val desired = if (enabled) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } else {
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        }
        val packageManager = context.packageManager
        // Solo se escribe si cambia, para no tocar PackageManager en cada arranque.
        if (packageManager.getComponentEnabledSetting(receiver) != desired) {
            packageManager.setComponentEnabledSetting(receiver, desired, PackageManager.DONT_KILL_APP)
        }
    }
}
