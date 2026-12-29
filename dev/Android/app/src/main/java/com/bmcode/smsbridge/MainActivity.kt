package com.bmcode.smsbridge

import android.graphics.Color
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.bmcode.smsbridge.ui.MessagesScreen
import com.bmcode.smsbridge.ui.MessagesViewModel
import com.bmcode.smsbridge.ui.PinScreen
import com.bmcode.smsbridge.ui.SessionViewModel
import com.bmcode.smsbridge.ui.SettingsScreen
import com.bmcode.smsbridge.ui.SettingsViewModel
import com.bmcode.smsbridge.ui.theme.SmsBridgeTheme

private enum class Screen { SETTINGS, MESSAGES }

class MainActivity : ComponentActivity() {

    private val session: SessionViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // La app es siempre clara, aunque el sistema esté en modo oscuro.
        enableEdgeToEdge(
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        // Impide capturas de pantalla y la miniatura de "recientes", que mostrarían la API Key.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)

        setContent {
            SmsBridgeTheme {
                val unlocked by session.unlocked.collectAsState()
                var screen by rememberSaveable { mutableStateOf(Screen.SETTINGS) }

                // Al salir de la app se vuelve a pedir el PIN y se regresa a Configuración.
                // Un giro de pantalla también dispara ON_STOP, por eso se ignora si la actividad se recrea.
                LifecycleEventEffect(Lifecycle.Event.ON_STOP) {
                    if (!isChangingConfigurations) {
                        session.lock()
                        screen = Screen.SETTINGS
                    }
                }

                if (!unlocked) {
                    PinScreen(onUnlock = session::unlock)
                } else {
                    val container = (application as SmsBridgeApp).container
                    when (screen) {
                        Screen.SETTINGS -> {
                            val settingsViewModel: SettingsViewModel = viewModel(
                                factory = viewModelFactory {
                                    initializer {
                                        SettingsViewModel(container.settingsRepository, container.activation)
                                    }
                                }
                            )
                            SettingsScreen(
                                viewModel = settingsViewModel,
                                onOpenMessages = { screen = Screen.MESSAGES },
                            )
                        }

                        Screen.MESSAGES -> {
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
                    }
                }
            }
        }
    }
}
