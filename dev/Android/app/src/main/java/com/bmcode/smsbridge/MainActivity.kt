package com.bmcode.smsbridge

import android.graphics.Color
import android.os.Bundle
import android.text.format.DateFormat
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.bmcode.smsbridge.ui.AccessFlow
import com.bmcode.smsbridge.ui.AccessStep
import com.bmcode.smsbridge.ui.AccessViewModel
import com.bmcode.smsbridge.ui.MessagesScreen
import com.bmcode.smsbridge.ui.MessagesViewModel
import com.bmcode.smsbridge.ui.SettingsScreen
import com.bmcode.smsbridge.ui.SettingsViewModel
import com.bmcode.smsbridge.ui.theme.SmsBridgeTheme
import java.util.Date

private enum class Screen { SETTINGS, MESSAGES }

class MainActivity : ComponentActivity() {

    private val container by lazy { (application as SmsBridgeApp).container }

    private val accessViewModel: AccessViewModel by viewModels {
        val appContext = applicationContext
        viewModelFactory {
            initializer {
                AccessViewModel(
                    accessRepository = container.accessRepository,
                    settingsRepository = container.settingsRepository,
                    linker = container.smsDeviceLinker,
                    // Con espacios fijos, «3:45 p. m.» no se parte entre dos líneas.
                    formatTime = { DateFormat.getTimeFormat(appContext).format(Date(it)).replace(' ', '\u00A0') },
                )
            }
        }
    }

    private val settingsViewModel: SettingsViewModel by viewModels {
        viewModelFactory {
            initializer { SettingsViewModel(container.settingsRepository, container.activation) }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // La app es siempre clara, aunque el sistema esté en modo oscuro.
        enableEdgeToEdge(
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        // Impide capturas de pantalla y la miniatura de "recientes", que mostrarían los datos de la app.
        // La versión de pruebas las permite, para poder revisar las pantallas.
        if (!BuildConfig.DEBUG) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }

        setContent {
            SmsBridgeTheme {
                val unlocked by container.accessRepository.unlocked.collectAsState()
                val access by accessViewModel.state.collectAsState()
                var screen by rememberSaveable { mutableStateOf(Screen.SETTINGS) }

                LaunchedEffect(unlocked) {
                    if (!unlocked) {
                        screen = Screen.SETTINGS
                        accessViewModel.onLocked()
                    }
                }
                LaunchedEffect(access.linked) {
                    if (access.linked) {
                        settingsViewModel.onLinked(keepEdits = access.fromSettings)
                        screen = Screen.SETTINGS
                        accessViewModel.onLinkedHandled()
                    }
                }

                when {
                    // Con la sesión abierta, la cámara y el código van sobre la configuración:
                    // al salir de ellos se vuelve a ella, nunca a la pantalla de acceso.
                    !unlocked || access.step != AccessStep.START -> AccessFlow(accessViewModel)

                    screen == Screen.MESSAGES -> {
                        BackHandler { screen = Screen.SETTINGS }
                        val messagesViewModel: MessagesViewModel = viewModel(
                            factory = viewModelFactory {
                                initializer {
                                    MessagesViewModel(container.pendingSmsRepository, container.workScheduler)
                                }
                            }
                        )
                        MessagesScreen(
                            viewModel = messagesViewModel,
                            onBack = { screen = Screen.SETTINGS },
                        )
                    }

                    else -> SettingsScreen(
                        viewModel = settingsViewModel,
                        onOpenMessages = { screen = Screen.MESSAGES },
                        retryAt = access.retryAt,
                        onRequestCode = accessViewModel::requestFromSettings,
                    )
                }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        container.accessRepository.onScreenVisible()
        accessViewModel.refreshWait()
    }

    override fun onStop() {
        super.onStop()
        container.accessRepository.onScreenHidden(recreating = isChangingConfigurations)
    }
}
