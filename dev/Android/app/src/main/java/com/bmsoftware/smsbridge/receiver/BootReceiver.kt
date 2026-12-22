package com.bmsoftware.smsbridge.receiver

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.bmsoftware.smsbridge.SmsBridgeApp

/**
 * Al encender el teléfono o actualizar la app, vuelve a levantar el servicio sin abrir la app.
 * Application.onCreate ya llama a syncOnStart; aquí solo se fuerza por si el proceso ya existía.
 */
class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            ACTION_QUICKBOOT_POWERON,
            -> (context.applicationContext as SmsBridgeApp).container.activation.syncOnStart()
        }
    }

    private companion object {
        /** Algunos fabricantes (HTC, Xiaomi antiguos) envían esta acción en lugar de BOOT_COMPLETED. */
        const val ACTION_QUICKBOOT_POWERON = "android.intent.action.QUICKBOOT_POWERON"
    }
}
