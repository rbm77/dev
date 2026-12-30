package com.bmcode.smsbridge.domain

sealed interface LinkResult {
    /** La API aceptó el código y entregó los datos del dispositivo. */
    data class Linked(val link: SmsDeviceLink) : LinkResult

    /** La API respondió 404: el código no sirve o la dirección no es la correcta. */
    data object InvalidCode : LinkResult

    /** No hay conexión a internet. */
    data object NoConnection : LinkResult

    /** Cualquier otra respuesta, o un fallo de red con internet disponible. */
    data object Failed : LinkResult
}
