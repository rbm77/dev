package com.bmcode.smsbridge.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.bmcode.smsbridge.SmsDeviceLinker
import com.bmcode.smsbridge.data.AccessRepository
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.domain.AppSettings
import com.bmcode.smsbridge.domain.LinkRequest
import com.bmcode.smsbridge.domain.LinkResult
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Pide un código, por QR o escrito, y con él vincula el teléfono y abre la configuración. */
class AccessViewModel(
    private val accessRepository: AccessRepository,
    private val settingsRepository: SettingsRepository,
    private val linker: SmsDeviceLinker,
    private val formatTime: (Long) -> String,
) : ViewModel() {

    private val _state = MutableStateFlow(initialState())
    val state: StateFlow<AccessUiState> = _state.asStateFlow()

    /** «Actualizar»: abre la cámara de una vez. Si hay un código comprobándose, muestra ese. */
    fun requestFromSettings() {
        if (!_state.value.checking) _state.value = initialState()
        _state.value = _state.value.copy(fromSettings = true)
        openScan()
    }

    /** Se cerró la sesión: ya no hay una configuración a la que volver. */
    fun onLocked() {
        _state.value = _state.value.copy(fromSettings = false)
    }

    fun openScan() = open(AccessStep.SCAN)

    fun openWriteCode() = open(AccessStep.WRITE)

    /** Desde la configuración se llega al código por la cámara, así que se vuelve a ella. */
    fun back() {
        val current = _state.value
        if (current.fromSettings && current.step == AccessStep.WRITE) openScan() else backToStart()
    }

    private fun backToStart() {
        _state.value = _state.value.copy(
            step = AccessStep.START,
            error = null,
            fieldErrors = emptySet(),
            retryAt = retryAt(),
        )
    }

    /** Vuelve a mirar si terminó la espera por intentos fallidos. */
    fun refreshWait() {
        _state.value = _state.value.copy(retryAt = retryAt())
    }

    fun onCodeChange(value: String) {
        // Se puede pegar con espacios o guiones: solo quedan los números.
        val digits = value.filter { it in '0'..'9' }.take(LinkRequest.CODE_LENGTH)
        val current = _state.value
        _state.value = current.copy(code = digits, fieldErrors = current.fieldErrors - AccessField.CODE, error = null)
    }

    fun onUrlChange(value: String) {
        val current = _state.value
        _state.value = current.copy(url = value, fieldErrors = current.fieldErrors - AccessField.URL, error = null)
    }

    /** La cámara entrega el mismo QR muchas veces: solo se atiende si no hay nada en curso ni un error a la vista. */
    fun onQrRead(content: String) {
        val current = _state.value
        if (current.step != AccessStep.SCAN || current.checking || current.error != null) return
        val request = LinkRequest.fromQr(content)
        if (request == null) {
            _state.value = current.copy(error = AccessError.UNKNOWN_QR)
        } else {
            link(request)
        }
    }

    fun onScanAgain() {
        _state.value = _state.value.copy(error = null)
    }

    fun onSubmit() {
        val current = _state.value
        if (current.checking) return
        val apiUrl = AppSettings.normalizeApiUrl(current.url)
        val errors = buildSet {
            if (!LinkRequest.isValidCode(current.code)) add(AccessField.CODE)
            if (apiUrl == null) add(AccessField.URL)
        }
        if (apiUrl == null || errors.isNotEmpty()) {
            _state.value = current.copy(fieldErrors = errors, error = null)
        } else {
            link(LinkRequest(apiUrl, current.code))
        }
    }

    /** La pantalla ya pasó a la configuración. */
    fun onLinkedHandled() {
        _state.value = initialState()
    }

    private fun open(step: AccessStep) {
        val retryAt = retryAt()
        _state.value = _state.value.copy(
            step = if (retryAt == null) step else AccessStep.START,
            error = null,
            fieldErrors = emptySet(),
            retryAt = retryAt,
        )
    }

    private fun link(request: LinkRequest) {
        _state.value = _state.value.copy(checking = true, error = null, fieldErrors = emptySet())
        viewModelScope.launch {
            // El código sirve una sola vez: aunque se cierre la pantalla, su resultado se guarda.
            withContext(NonCancellable) {
                when (linker.link(request.apiUrl, request.code)) {
                    is LinkResult.Linked -> {
                        accessRepository.onCodeAccepted()
                        _state.value = _state.value.copy(linked = true)
                    }

                    LinkResult.InvalidCode -> {
                        accessRepository.onCodeRejected()
                        showError(AccessError.INVALID_CODE)
                    }

                    LinkResult.NoConnection -> showError(AccessError.NO_CONNECTION)
                    LinkResult.Failed -> showError(AccessError.FAILED)
                }
            }
        }
    }

    private fun showError(error: AccessError) {
        val current = _state.value
        val retryAt = retryAt()
        // Con la espera activa se vuelve al inicio o a la configuración, que es donde se avisa la hora.
        val step = if (retryAt == null) current.step else AccessStep.START
        _state.value = current.copy(
            step = step,
            checking = false,
            error = if (step == AccessStep.START) null else error,
            retryAt = retryAt,
        )
    }

    private fun initialState() = AccessUiState(url = settingsRepository.load().apiUrl, retryAt = retryAt())

    private fun retryAt(): String? = accessRepository.waitEndsAt()?.let(formatTime)
}
