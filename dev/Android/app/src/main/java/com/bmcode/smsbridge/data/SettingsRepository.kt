package com.bmcode.smsbridge.data

import android.content.Context
import androidx.core.content.edit
import com.bmcode.smsbridge.domain.AppSettings
import com.bmcode.smsbridge.domain.SmsDeviceLink
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Configuración, vinculación e interruptor de la app en SharedPreferences, en claro.
 * Se cachea en memoria para que el worker y el receptor lean sin esperar a disco.
 */
class SettingsRepository(context: Context) {

    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    @Volatile
    private var cached: AppSettings = read()

    @Volatile
    private var cachedEnabled: Boolean = prefs.getBoolean(KEY_ENABLED, false)

    private val _changes = MutableStateFlow(cached)

    /** Para que la pantalla muestre los cambios que llegan mientras está abierta. */
    val changes: StateFlow<AppSettings> = _changes.asStateFlow()

    fun load(): AppSettings = cached

    /** Enviar exige las dos cosas: el dispositivo habilitado en el sistema y el interruptor de la app encendido. */
    fun canSend(): Boolean = cachedEnabled && cached.link?.isEnabled == true

    /** Guarda lo que se edita a mano. No cambia la vinculación ni el interruptor. */
    @Synchronized
    fun saveEditable(apiUrl: String, retryMinutes: Int) {
        prefs.edit {
            putString(KEY_API_URL, apiUrl)
            putInt(KEY_RETRY_MINUTES, retryMinutes)
        }
        update(cached.copy(apiUrl = apiUrl, retryMinutes = retryMinutes))
    }

    /**
     * Reemplaza la dirección y la vinculación. No cambia los minutos ni el interruptor.
     * Espera a que quede escrito en disco, porque el código ya se usó y no se puede repetir.
     * Devuelve false si no se pudo escribir.
     */
    @Synchronized
    fun saveLink(apiUrl: String, link: SmsDeviceLink): Boolean {
        val written = prefs.edit()
            .putString(KEY_API_URL, apiUrl)
            .putLong(KEY_SMS_DEVICE_ID, link.smsDeviceId)
            .putLong(KEY_COMPANY_ID, link.companyId)
            .putString(KEY_TOKEN, link.token)
            .putBoolean(KEY_DEVICE_ENABLED, link.isEnabled)
            .commit()
        // SharedPreferences conserva el cambio en memoria aunque falle el disco.
        update(cached.copy(apiUrl = apiUrl, link = link))
        return written
    }

    /**
     * Anota que el sistema detuvo el dispositivo. [link] es la vinculación con la que se envió.
     * Devuelve false si ya se reemplazó: esa respuesta es vieja y no debe detener la nueva.
     */
    @Synchronized
    fun markDeviceStopped(link: SmsDeviceLink): Boolean {
        // Se compara el objeto y no su contenido: volver a vincular entrega el mismo token.
        if (cached.link !== link) return false
        prefs.edit { putBoolean(KEY_DEVICE_ENABLED, false) }
        update(cached.copy(link = link.copy(isEnabled = false)))
        return true
    }

    private fun update(settings: AppSettings) {
        cached = settings
        _changes.value = settings
    }

    /** Interruptor «Recibir y enviar mensajes» de la app. */
    fun isEnabled(): Boolean = cachedEnabled

    fun setEnabled(value: Boolean) {
        prefs.edit { putBoolean(KEY_ENABLED, value) }
        cachedEnabled = value
    }

    private fun read() = AppSettings(
        apiUrl = prefs.getString(KEY_API_URL, "").orEmpty(),
        retryMinutes = prefs.getInt(KEY_RETRY_MINUTES, AppSettings.DEFAULT_RETRY_MINUTES),
        link = prefs.getString(KEY_TOKEN, null)?.let { token ->
            SmsDeviceLink(
                smsDeviceId = prefs.getLong(KEY_SMS_DEVICE_ID, 0L),
                companyId = prefs.getLong(KEY_COMPANY_ID, 0L),
                token = token,
                isEnabled = prefs.getBoolean(KEY_DEVICE_ENABLED, false),
            )
        },
    )

    internal companion object {
        const val PREFS_NAME = "settings"
        private const val KEY_API_URL = "api_url"
        private const val KEY_RETRY_MINUTES = "retry_minutes"
        private const val KEY_SMS_DEVICE_ID = "sms_device_id"
        private const val KEY_COMPANY_ID = "company_id"
        private const val KEY_TOKEN = "sms_device_token"
        private const val KEY_DEVICE_ENABLED = "sms_device_enabled"
        private const val KEY_ENABLED = "enabled"
    }
}
