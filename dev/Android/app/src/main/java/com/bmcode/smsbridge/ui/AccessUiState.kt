package com.bmcode.smsbridge.ui

enum class AccessStep { START, SCAN, WRITE }

enum class AccessError { INVALID_CODE, NO_CONNECTION, FAILED, UNKNOWN_QR }

enum class AccessField { CODE, URL }

/** Estado común de las tres pantallas de acceso: inicio, cámara y código escrito a mano. */
data class AccessUiState(
    val step: AccessStep = AccessStep.START,
    val code: String = "",
    val url: String = "",
    val fieldErrors: Set<AccessField> = emptySet(),
    /** Se está comprobando el código en el API. */
    val checking: Boolean = false,
    val error: AccessError? = null,
    /** Hora, ya con formato, desde la que se puede volver a intentar. Null si no hay espera. */
    val retryAt: String? = null,
    /** El código se aceptó y falta pasar a la configuración. */
    val linked: Boolean = false,
)
