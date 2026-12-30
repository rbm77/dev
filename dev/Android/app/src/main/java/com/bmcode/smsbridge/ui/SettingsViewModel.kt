package com.bmcode.smsbridge.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.bmcode.smsbridge.ActivationController
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.domain.AppSettings
import com.bmcode.smsbridge.domain.SmsDeviceLink
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class SettingsFormState(
    val url: String = "",
    val retryMinutes: String = "",
    /** Solo lectura. Null mientras el teléfono no esté vinculado. */
    val companyId: Long? = null,
    val smsDeviceId: Long? = null,
    /** Si está habilitado en el sistema, según la última respuesta del API. */
    val deviceEnabled: Boolean? = null,
    val errors: Set<SettingsField> = emptySet(),
    val saved: Boolean = false,
)

enum class SettingsField { URL, RETRY_MINUTES }

class SettingsViewModel(
    private val settingsRepository: SettingsRepository,
    private val activation: ActivationController,
) : ViewModel() {

    private val _state = MutableStateFlow(savedState())
    val state: StateFlow<SettingsFormState> = _state.asStateFlow()

    init {
        // El sistema puede detener el dispositivo con la pantalla abierta. Lo escrito sin guardar no se toca.
        viewModelScope.launch {
            settingsRepository.changes.collect { _state.value = _state.value.withLink(it.link) }
        }
    }

    /**
     * El teléfono se vinculó con otro código. [keepEdits] conserva los minutos sin guardar;
     * la dirección siempre es la del código.
     */
    fun onLinked(keepEdits: Boolean) {
        val saved = savedState()
        _state.value = if (keepEdits) {
            _state.value.withLink(settingsRepository.load().link).copy(
                url = saved.url,
                errors = _state.value.errors - SettingsField.URL,
            )
        } else {
            saved
        }
    }

    fun onFieldChanged(field: SettingsField, value: String) {
        val current = _state.value
        val updated = when (field) {
            SettingsField.URL -> current.copy(url = value)
            SettingsField.RETRY_MINUTES -> current.copy(retryMinutes = value)
        }
        _state.value = updated.copy(errors = current.errors - field, saved = false)
    }

    /** Valida y guarda lo que se edita a mano. */
    fun save() {
        val form = _state.value
        val apiUrl = AppSettings.normalizeApiUrl(form.url)
        val errors = validate(form)
        if (apiUrl == null || errors.isNotEmpty()) {
            _state.value = form.copy(errors = errors, saved = false)
            return
        }

        settingsRepository.saveEditable(apiUrl, form.retryMinutes.trim().toInt())
        // Se muestra la dirección tal como quedó guardada, sin la barra final.
        _state.value = form.copy(url = apiUrl, errors = emptySet(), saved = true)
    }

    /** Se llama cuando el aviso de "guardado" ya se mostró, para que no vuelva a aparecer. */
    fun onSaveMessageShown() {
        _state.value = _state.value.copy(saved = false)
    }

    /** Vuelve a publicar la notificación del servicio, que Android descartó mientras faltaba el permiso. */
    fun onNotificationsGranted() = activation.sync()

    private fun validate(state: SettingsFormState): Set<SettingsField> = buildSet {
        if (AppSettings.normalizeApiUrl(state.url) == null) add(SettingsField.URL)
        val retry = state.retryMinutes.trim().toIntOrNull()
        if (retry == null || retry < 1) add(SettingsField.RETRY_MINUTES)
    }

    private fun savedState(): SettingsFormState {
        val settings = settingsRepository.load()
        return SettingsFormState(
            url = settings.apiUrl,
            retryMinutes = settings.retryMinutes.toString(),
        ).withLink(settings.link)
    }

    private fun SettingsFormState.withLink(link: SmsDeviceLink?) = copy(
        companyId = link?.companyId,
        smsDeviceId = link?.smsDeviceId,
        deviceEnabled = link?.isEnabled,
    )
}
