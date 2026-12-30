package com.bmcode.smsbridge.domain

/** Resultado de intentar activar la app. */
sealed interface ActivationResult {
    data object Enabled : ActivationResult

    /** El teléfono no está vinculado con un dispositivo del sistema. */
    data object NotLinked : ActivationResult

    /** Falta el permiso para recibir SMS. */
    data object MissingPermission : ActivationResult
}
