package com.bmcode.smsbridge.data.remote

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import com.bmcode.smsbridge.domain.LinkResult
import com.bmcode.smsbridge.domain.SendResult
import com.bmcode.smsbridge.domain.SmsApiClient
import com.bmcode.smsbridge.domain.SmsDeviceLink
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.IOException
import java.io.InputStream
import java.net.HttpURLConnection
import java.net.URL

class HttpSmsApiClient(context: Context) : SmsApiClient {

    private val connectivityManager: ConnectivityManager? =
        context.applicationContext.getSystemService(ConnectivityManager::class.java)

    override suspend fun link(apiUrl: String, linkCode: String): LinkResult {
        val body = JSONObject().put("linkCode", linkCode)
        return when (val outcome = post("$apiUrl/sms-devices/link", body)) {
            is Outcome.Response -> ApiResponses.toLinkResult(outcome.statusCode, outcome.body)
            Outcome.Failure -> LinkResult.Failed
            Outcome.NoConnection -> LinkResult.NoConnection
        }
    }

    override suspend fun send(apiUrl: String, link: SmsDeviceLink, text: String): SendResult {
        val headers = mapOf(
            "X-Sms-Device-Id" to link.smsDeviceId.toString(),
            "X-Sms-Device-Token" to link.token,
        )
        val body = JSONObject().put("messageText", text)
        return when (val outcome = post("$apiUrl/sms-ingestion/receive", body, headers)) {
            is Outcome.Response -> ApiResponses.toSendResult(outcome.statusCode, outcome.body)
            Outcome.Failure -> SendResult.Rejected
            Outcome.NoConnection -> SendResult.NoConnection
        }
    }

    private suspend fun post(
        address: String,
        body: JSONObject,
        headers: Map<String, String> = emptyMap(),
    ): Outcome = withContext(Dispatchers.IO) {
        val connection = try {
            val url = URL(address)
            // Solo se acepta HTTPS; cualquier otra URL es un fallo normal.
            if (url.protocol != "https") return@withContext Outcome.Failure
            url.openConnection() as HttpURLConnection
        } catch (e: Exception) {
            return@withContext Outcome.Failure
        }

        try {
            val bytes = body.toString().toByteArray(Charsets.UTF_8)
            connection.requestMethod = "POST"
            connection.connectTimeout = CONNECT_TIMEOUT_MS
            connection.readTimeout = READ_TIMEOUT_MS
            connection.doOutput = true
            // Una redirección no debe cambiar el método (POST → GET) en silencio.
            // Cualquier 3xx cuenta como rechazo.
            connection.instanceFollowRedirects = false
            // Con longitud fija Android no repite el POST por su cuenta: el código sirve
            // una sola vez y un SMS no debe llegar dos veces.
            connection.setFixedLengthStreamingMode(bytes.size)
            connection.setRequestProperty("Content-Type", "application/json")
            headers.forEach(connection::setRequestProperty)
            connection.outputStream.use { it.write(bytes) }

            val statusCode = connection.responseCode
            val stream = if (statusCode < HttpURLConnection.HTTP_BAD_REQUEST) {
                connection.inputStream
            } else {
                connection.errorStream
            }
            Outcome.Response(statusCode, stream?.use(::readBody).orEmpty())
        } catch (e: IOException) {
            if (hasInternet()) Outcome.Failure else Outcome.NoConnection
        } finally {
            connection.disconnect()
        }
    }

    /** Las respuestas de la API son cortas; lo que pase del límite se ignora. */
    private fun readBody(stream: InputStream): String {
        val buffer = ByteArray(MAX_BODY_BYTES)
        var size = 0
        while (size < buffer.size) {
            val read = stream.read(buffer, size, buffer.size - size)
            if (read < 0) break
            size += read
        }
        return String(buffer, 0, size, Charsets.UTF_8)
    }

    private fun hasInternet(): Boolean {
        val cm = connectivityManager ?: return false
        val capabilities = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
        return capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }

    private sealed interface Outcome {
        data class Response(val statusCode: Int, val body: String) : Outcome
        data object Failure : Outcome
        data object NoConnection : Outcome
    }

    private companion object {
        const val CONNECT_TIMEOUT_MS = 10_000
        const val READ_TIMEOUT_MS = 15_000
        const val MAX_BODY_BYTES = 8 * 1024
    }
}
