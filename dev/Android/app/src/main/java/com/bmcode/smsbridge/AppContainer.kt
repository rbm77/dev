package com.bmcode.smsbridge

import android.content.Context
import androidx.room.Room
import androidx.work.WorkManager
import com.bmcode.smsbridge.data.AccessRepository
import com.bmcode.smsbridge.data.OldVersionCleanup
import com.bmcode.smsbridge.data.PendingSmsRepository
import com.bmcode.smsbridge.data.SettingsRepository
import com.bmcode.smsbridge.data.local.AppDatabase
import com.bmcode.smsbridge.data.remote.HttpSmsApiClient
import com.bmcode.smsbridge.domain.SmsApiClient
import com.bmcode.smsbridge.work.SmsWorkScheduler
import kotlinx.coroutines.CoroutineScope

/** Composition root manual. Cada dependencia se crea la primera vez que se usa. */
class AppContainer(context: Context, private val appScope: CoroutineScope) {
    private val appContext = context.applicationContext

    init {
        // Antes que nada: ningún componente debe llegar a leer los datos de la versión anterior.
        OldVersionCleanup.run(appContext)
    }

    val database: AppDatabase by lazy {
        Room.databaseBuilder(appContext, AppDatabase::class.java, AppDatabase.FILE_NAME).build()
    }

    val pendingSmsRepository: PendingSmsRepository by lazy {
        PendingSmsRepository(database.pendingSmsDao())
    }

    val settingsRepository: SettingsRepository by lazy { SettingsRepository(appContext) }

    val accessRepository: AccessRepository by lazy { AccessRepository(appContext) }

    val smsApiClient: SmsApiClient by lazy { HttpSmsApiClient(appContext) }

    val smsDeviceLinker: SmsDeviceLinker by lazy {
        SmsDeviceLinker(smsApiClient, settingsRepository, pendingSmsRepository, activation)
    }

    val workScheduler: SmsWorkScheduler by lazy {
        SmsWorkScheduler(WorkManager.getInstance(appContext))
    }

    val activation: ActivationController by lazy {
        ActivationController(
            context = appContext,
            settingsRepository = settingsRepository,
            pendingSmsRepository = pendingSmsRepository,
            scheduler = workScheduler,
            appScope = appScope,
        )
    }
}
