package com.bmcode.smsbridge.data

import android.content.Context
import android.content.SharedPreferences
import androidx.core.content.edit
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import java.util.concurrent.TimeUnit

/**
 * Entrada a la configuración: sesión abierta e intentos fallidos.
 * Solo compara marcas de tiempo; no deja nada corriendo. Se usa desde el hilo principal.
 */
class AccessRepository(
    private val prefs: SharedPreferences,
    private val now: () -> Long = System::currentTimeMillis,
) {
    constructor(context: Context) : this(context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE))

    private val _unlocked = MutableStateFlow(false)

    /** True mientras se pueda ver la configuración sin pedir otro código. */
    val unlocked: StateFlow<Boolean> = _unlocked.asStateFlow()

    /** Al abrir la app desde su aviso, la pantalla nueva aparece antes de que se oculte la anterior. */
    private var visibleScreens = 0

    fun onScreenVisible() {
        visibleScreens++
        val leftAt = prefs.getLong(KEY_LEFT_AT, NONE)
        // Sin marca de salida no hay nada que comparar: es un giro, o no había sesión.
        if (leftAt == NONE) return
        _unlocked.value = isWithin(leftAt, SESSION_MS)
        prefs.edit { remove(KEY_LEFT_AT) }
    }

    /** [recreating]: la pantalla se vuelve a crear enseguida, por ejemplo al girar el teléfono. */
    fun onScreenHidden(recreating: Boolean) {
        visibleScreens--
        if (visibleScreens == 0 && !recreating && _unlocked.value) markLeft()
    }

    /** Un código aceptado abre la sesión y borra los intentos fallidos. */
    fun onCodeAccepted() {
        clearFailures()
        _unlocked.value = true
        // Si la respuesta llegó con la app oculta, los 10 minutos empiezan ya.
        if (visibleScreens == 0) markLeft()
    }

    fun onCodeRejected() {
        val failures = prefs.getInt(KEY_FAILURES, 0) + 1
        prefs.edit {
            putInt(KEY_FAILURES, failures)
            if (failures >= MAX_FAILURES) putLong(KEY_WAIT_FROM, now())
        }
    }

    /** Momento en que termina la espera por intentos fallidos. Null si se puede intentar. */
    fun waitEndsAt(): Long? {
        val waitFrom = prefs.getLong(KEY_WAIT_FROM, NONE)
        if (waitFrom == NONE) return null
        if (isWithin(waitFrom, WAIT_MS)) return waitFrom + WAIT_MS
        clearFailures()
        return null
    }

    private fun markLeft() = prefs.edit { putLong(KEY_LEFT_AT, now()) }

    private fun clearFailures() = prefs.edit {
        remove(KEY_FAILURES)
        remove(KEY_WAIT_FROM)
    }

    /** Si el reloj del teléfono se atrasa, el plazo se da por cumplido. */
    private fun isWithin(start: Long, durationMs: Long): Boolean = now() - start in 0 until durationMs

    private companion object {
        const val PREFS_NAME = "access"
        const val KEY_LEFT_AT = "left_at"
        const val KEY_FAILURES = "failures"
        const val KEY_WAIT_FROM = "wait_from"
        const val NONE = -1L
        const val MAX_FAILURES = 4
        val SESSION_MS = TimeUnit.MINUTES.toMillis(10)
        val WAIT_MS = TimeUnit.MINUTES.toMillis(10)
    }
}
