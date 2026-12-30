package com.bmcode.smsbridge.data

import android.content.Context
import androidx.core.content.edit
import com.bmcode.smsbridge.data.local.AppDatabase

/**
 * Borra una sola vez lo que dejó la versión que usaba una clave de API:
 * la configuración completa, la clave y los SMS pendientes.
 */
object OldVersionCleanup {

    private const val KEY_DATA_VERSION = "data_version"
    private const val DATA_VERSION = 2

    /** Debe ejecutarse antes de leer la configuración o abrir la base de datos. */
    fun run(context: Context) {
        val prefs = context.getSharedPreferences(SettingsRepository.PREFS_NAME, Context.MODE_PRIVATE)
        if (prefs.getInt(KEY_DATA_VERSION, 0) >= DATA_VERSION) return

        // La marca se escribe al final: si el proceso muere antes, la limpieza se repite.
        context.deleteDatabase(AppDatabase.FILE_NAME)
        prefs.edit(commit = true) {
            clear()
            putInt(KEY_DATA_VERSION, DATA_VERSION)
        }
    }
}
