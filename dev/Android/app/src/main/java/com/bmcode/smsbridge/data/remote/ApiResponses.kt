package com.bmcode.smsbridge.data.remote

import com.bmcode.smsbridge.domain.LinkResult
import com.bmcode.smsbridge.domain.SendResult
import com.bmcode.smsbridge.domain.SmsDeviceLink
import org.json.JSONException
import org.json.JSONObject
import java.net.HttpURLConnection

/** Traduce las respuestas de la API. El cuerpo puede venir vacío o no ser JSON. */
internal object ApiResponses {

    private const val STOPPED_CODE = "SMS_DEVICE_STOPPED"
    private val TOKEN_FORMAT = Regex("[A-Za-z0-9]{16}")

    fun toLinkResult(statusCode: Int, body: String): LinkResult = when (statusCode) {
        HttpURLConnection.HTTP_OK -> parseLink(body)?.let(LinkResult::Linked) ?: LinkResult.Failed
        HttpURLConnection.HTTP_NOT_FOUND -> LinkResult.InvalidCode
        else -> LinkResult.Failed
    }

    fun toSendResult(statusCode: Int, body: String): SendResult = when {
        statusCode == HttpURLConnection.HTTP_ACCEPTED -> SendResult.Accepted
        // Un 403 sin el código propio, por ejemplo de un cortafuegos, no detiene la app.
        statusCode == HttpURLConnection.HTTP_FORBIDDEN && hasStoppedCode(body) -> SendResult.Stopped
        else -> SendResult.Rejected
    }

    private fun parseLink(body: String): SmsDeviceLink? = try {
        val json = JSONObject(body)
        SmsDeviceLink(
            smsDeviceId = json.getLong("smsDeviceId"),
            companyId = json.getLong("companyId"),
            token = json.getString("token"),
            isEnabled = json.getBoolean("isEnabled"),
        ).takeIf { it.smsDeviceId > 0L && it.companyId > 0L && TOKEN_FORMAT.matches(it.token) }
    } catch (e: JSONException) {
        null
    }

    private fun hasStoppedCode(body: String): Boolean = try {
        JSONObject(body).optString("code") == STOPPED_CODE
    } catch (e: JSONException) {
        false
    }
}
