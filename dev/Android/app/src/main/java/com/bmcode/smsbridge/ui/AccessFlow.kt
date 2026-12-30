package com.bmcode.smsbridge.ui

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect

/**
 * Las tres pantallas de acceso. [onCancel] solo existe cuando se pide otro código
 * desde la configuración, para poder volver a ella.
 */
@Composable
fun AccessFlow(viewModel: AccessViewModel, onCancel: (() -> Unit)?) {
    val state by viewModel.state.collectAsState()

    LifecycleEventEffect(Lifecycle.Event.ON_START) { viewModel.refreshWait() }
    BackHandler(enabled = state.step != AccessStep.START || onCancel != null) {
        if (state.step != AccessStep.START) viewModel.backToStart() else onCancel?.invoke()
    }

    when (state.step) {
        AccessStep.START -> AccessScreen(
            state = state,
            onScan = viewModel::openScan,
            onWriteCode = viewModel::openWriteCode,
            onRetry = viewModel::refreshWait,
            onCancel = onCancel,
        )

        AccessStep.SCAN -> ScanStep(state, viewModel)

        AccessStep.WRITE -> WriteCodeScreen(
            state = state,
            onCodeChange = viewModel::onCodeChange,
            onUrlChange = viewModel::onUrlChange,
            onSubmit = viewModel::onSubmit,
            onBack = viewModel::backToStart,
        )
    }
}

/** La cámara y su permiso. Sin cámara siempre queda la opción de escribir el código. */
@Composable
private fun ScanStep(state: AccessUiState, viewModel: AccessViewModel) {
    val context = LocalContext.current
    val activity = context as? Activity
    var granted by remember { mutableStateOf(isCameraGranted(context)) }
    // Mientras se responde el permiso no se muestra el aviso de que falta.
    var answered by rememberSaveable { mutableStateOf(false) }
    var requested by rememberSaveable { mutableStateOf(false) }
    var cameraFailed by remember { mutableStateOf(false) }
    // True si Android ya no muestra la pregunta: entonces el permiso se da en los ajustes de la app.
    var openSettingsIfDenied by rememberSaveable { mutableStateOf(false) }

    fun canExplain() = activity != null &&
        ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.CAMERA)

    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { result ->
        granted = result
        answered = true
        if (!result && openSettingsIfDenied && !canExplain()) openAppSettings(context)
    }

    LaunchedEffect(Unit) {
        if (!granted && !requested) {
            requested = true
            permissionLauncher.launch(Manifest.permission.CAMERA)
        }
    }
    // Al volver de los ajustes del sistema se relee el permiso.
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { granted = isCameraGranted(context) }

    ScanScreen(
        state = state,
        cameraAllowed = if (granted) !cameraFailed else !answered,
        onAllowCamera = {
            if (granted) {
                cameraFailed = false
            } else {
                openSettingsIfDenied = !canExplain()
                permissionLauncher.launch(Manifest.permission.CAMERA)
            }
        },
        onScanAgain = viewModel::onScanAgain,
        onWriteCode = viewModel::openWriteCode,
        onClose = viewModel::backToStart,
    ) {
        if (granted) {
            QrCamera(onRead = viewModel::onQrRead, onFailed = { cameraFailed = true })
        }
    }
}

private fun isCameraGranted(context: Context): Boolean =
    ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

private fun openAppSettings(context: Context) {
    try {
        context.startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${context.packageName}"))
        )
    } catch (e: ActivityNotFoundException) {
        // Sin esa pantalla queda la opción de escribir el código.
    }
}
