package com.bmcode.smsbridge.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.bmcode.smsbridge.ActivationController
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.domain.ActivationResult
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
    /** Si está habilitado en Buslogix, según la última respuesta del API. No depende del interruptor. */
    val deviceEnabled: Boolean? = null,
    val errors: Set<SettingsField> = emptySet(),
    val saved: Boolean = false,
    /** Valor del interruptor en el formulario. Se aplica al guardar. */
    val enabled: Boolean = false,
    /** Estado que está aplicado de verdad en este momento. */
    val appliedEnabled: Boolean = false,
    val enableError: ActivationResult? = null,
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
     * El teléfono se vinculó con otro código. [keepEdits] conserva los minutos y el interruptor
     * sin guardar; la dirección siempre es la del código.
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

    /** Solo cambia el formulario. El interruptor no tiene efecto hasta que se guarda. */
    fun onEnabledToggled(wanted: Boolean) {
        _state.value = _state.value.copy(enabled = wanted, saved = false, enableError = null)
    }

    /**
     * Guarda la configuración y aplica el interruptor.
     * Activar exige un teléfono vinculado y el permiso de SMS. Si falla, la app queda desactivada y se indica el motivo.
     */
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
        val current = form.copy(url = apiUrl)

        if (current.enabled) {
            when (val result = activation.enable()) {
                ActivationResult.Enabled -> _state.value = current.copy(
                    errors = emptySet(),
                    saved = true,
                    appliedEnabled = true,
                    enableError = null,
                )

                else -> {
                    if (activation.isEnabled()) activation.disable()
                    _state.value = current.copy(
                        enabled = false,
                        appliedEnabled = false,
                        errors = emptySet(),
                        saved = false,
                        enableError = result,
                    )
                }
            }
            return
        }

        if (activation.isEnabled()) activation.disable()
        _state.value = current.copy(
            errors = emptySet(),
            saved = true,
            appliedEnabled = false,
            enableError = null,
        )
    }

    /** Se llama cuando el aviso de "guardado" ya se mostró, para que no vuelva a aparecer. */
    fun onSaveMessageShown() {
        _state.value = _state.value.copy(saved = false)
    }

    fun onEnableErrorShown() {
        _state.value = _state.value.copy(enableError = null)
    }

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
            enabled = activation.isEnabled(),
            appliedEnabled = activation.isEnabled(),
        ).withLink(settings.link)
    }

    private fun SettingsFormState.withLink(link: SmsDeviceLink?) = copy(
        companyId = link?.companyId,
        smsDeviceId = link?.smsDeviceId,
        deviceEnabled = link?.isEnabled,
    )
}
