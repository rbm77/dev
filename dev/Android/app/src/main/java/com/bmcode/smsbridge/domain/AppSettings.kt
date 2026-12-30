package com.bmcode.smsbridge.domain

import java.net.MalformedURLException
import java.net.URL

data class AppSettings(
    /** Dirección base de la API, normalizada con [normalizeApiUrl]. */
    val apiUrl: String,
    val retryMinutes: Int,
    /** Datos que entregó la API al vincular. Null mientras el teléfono no esté vinculado. */
    val link: SmsDeviceLink?,
) {
    companion object {
        const val DEFAULT_RETRY_MINUTES = 3

        /**
         * Deja la dirección sin espacios ni barras finales.
         * Devuelve null si no es una dirección base https.
         */
        fun normalizeApiUrl(value: String): String? {
            val trimmed = value.trim().trimEnd('/')
            if (trimmed.any { it.isWhitespace() }) return null
            val parsed = try {
                URL(trimmed)
            } catch (e: MalformedURLException) {
                return null
            }
            val isBaseUrl = parsed.protocol == "https" &&
                !parsed.host.isNullOrEmpty() &&
                parsed.port <= MAX_PORT &&
                parsed.query == null &&
                parsed.ref == null
            return if (isBaseUrl) trimmed else null
        }

        private const val MAX_PORT = 65_535
    }
}
