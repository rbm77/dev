package com.bmcode.smsbridge

import com.bmcode.smsbridge.data.PendingSmsRepository
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.domain.LinkResult
import com.bmcode.smsbridge.domain.SmsApiClient
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.withContext

/** Vincula el teléfono con el código del sistema y guarda los datos recibidos. */
class SmsDeviceLinker(
    private val apiClient: SmsApiClient,
    private val settingsRepository: SettingsRepository,
    private val pendingSmsRepository: PendingSmsRepository,
    private val activation: ActivationController,
) {
    /**
     * [apiUrl] ya viene normalizada. Vincular no cambia el interruptor de la app: si estaba
     * encendido, se reanuda o se detiene según el estado que entregó la API.
     * No se cancela a medias: el código sirve una sola vez y su respuesta se perdería.
     */
    suspend fun link(apiUrl: String, linkCode: String): LinkResult = withContext(NonCancellable) {
        val result = apiClient.link(apiUrl, linkCode)
        if (result !is LinkResult.Linked) return@withContext result

        // Los SMS de una empresa no pueden llegar a otra: se borran antes de cambiar los datos.
        val previous = settingsRepository.load().link
        if (previous != null && previous.companyId != result.link.companyId) {
            pendingSmsRepository.deleteAll()
        }
        val saved = settingsRepository.saveLink(apiUrl, result.link)
        activation.sync()
        if (saved) result else LinkResult.Failed
    }
}
