package com.bmcode.smsbridge.domain

interface SmsApiClient {
    /** Cambia el código de 10 dígitos, que sirve una sola vez, por los datos del dispositivo. */
    suspend fun link(apiUrl: String, linkCode: String): LinkResult

    suspend fun send(apiUrl: String, link: SmsDeviceLink, text: String): SendResult
}
