package com.bmcode.smsbridge.domain

import org.json.JSONException
import org.json.JSONObject

/** Lo necesario para vincular: la dirección, ya normalizada, y el código de 10 dígitos. */
data class LinkRequest(val apiUrl: String, val code: String) {
    companion object {
        const val CODE_LENGTH = 10

        fun isValidCode(code: String): Boolean = code.length == CODE_LENGTH && code.all { it in '0'..'9' }

        /** Lee el contenido del QR: `{"url":"https://…","code":"3124850917"}`. Null si es otro QR. */
        fun fromQr(content: String): LinkRequest? {
            val json = try {
                JSONObject(content)
            } catch (e: JSONException) {
                return null
            }
            val apiUrl = AppSettings.normalizeApiUrl(json.optString("url")) ?: return null
            val code = json.optString("code")
            return if (isValidCode(code)) LinkRequest(apiUrl, code) else null
        }
    }
}
