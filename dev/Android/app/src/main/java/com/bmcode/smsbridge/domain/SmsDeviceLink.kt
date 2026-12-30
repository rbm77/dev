package com.bmcode.smsbridge.domain

/** Vinculación del teléfono con un dispositivo SMS del sistema. */
data class SmsDeviceLink(
    val smsDeviceId: Long,
    val companyId: Long,
    val token: String,
    /** Estado del dispositivo en el sistema. Es lo único que decide si la app recibe y envía. */
    val isEnabled: Boolean,
) {
    /** El token no debe aparecer en registros ni en mensajes de error. */
    override fun toString() =
        "SmsDeviceLink(smsDeviceId=$smsDeviceId, companyId=$companyId, isEnabled=$isEnabled)"
}
