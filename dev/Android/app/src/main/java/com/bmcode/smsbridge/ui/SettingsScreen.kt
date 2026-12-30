package com.bmcode.smsbridge.ui

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.relocation.BringIntoViewRequester
import androidx.compose.foundation.relocation.bringIntoViewRequester
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.domain.ActivationResult
import com.bmcode.smsbridge.ui.theme.Danger
import com.bmcode.smsbridge.ui.theme.DangerMuted
import com.bmcode.smsbridge.ui.theme.Ivory
import com.bmcode.smsbridge.ui.theme.Success
import com.bmcode.smsbridge.ui.theme.SuccessMuted
import com.bmcode.smsbridge.ui.theme.TerracottaDark
import com.bmcode.smsbridge.ui.theme.WarmGray
import com.bmcode.smsbridge.ui.theme.Warning
import com.bmcode.smsbridge.ui.theme.WarningMuted
import kotlinx.coroutines.launch

@Composable
fun SettingsScreen(
    viewModel: SettingsViewModel,
    onOpenMessages: () -> Unit,
    onRequestCode: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val state by viewModel.state.collectAsState()
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val connectionSection = remember { BringIntoViewRequester() }
    val snackbarHostState = remember { SnackbarHostState() }
    val savedMessage = stringResource(R.string.settings_saved)
    val notLinkedMessage = stringResource(R.string.enable_error_not_linked)
    val missingPermissionMessage = stringResource(R.string.enable_error_permission)

    var hasSmsPermission by remember { mutableStateOf(isSmsPermissionGranted(context)) }
    var ignoringBattery by remember { mutableStateOf(isIgnoringBatteryOptimizations(context)) }

    val smsPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted -> hasSmsPermission = granted }

    var hasNotificationPermission by remember { mutableStateOf(isNotificationPermissionGranted(context)) }
    val notificationPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted -> hasNotificationPermission = granted }

    val batteryLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { ignoringBattery = isIgnoringBatteryOptimizations(context) }

    // Al volver de los ajustes del sistema se releen los estados.
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) {
        hasSmsPermission = isSmsPermissionGranted(context)
        hasNotificationPermission = isNotificationPermissionGranted(context)
        ignoringBattery = isIgnoringBatteryOptimizations(context)
    }

    LaunchedEffect(state.saved) {
        if (state.saved) {
            snackbarHostState.showSnackbar(savedMessage)
            viewModel.onSaveMessageShown()
        }
    }

    LaunchedEffect(state.enableError) {
        val error = state.enableError
        if (error != null) {
            val message = when (error) {
                ActivationResult.NotLinked -> notLinkedMessage
                ActivationResult.MissingPermission -> missingPermissionMessage
                ActivationResult.Enabled -> null
            }
            if (message != null) snackbarHostState.showSnackbar(message)
            viewModel.onEnableErrorShown()
        }
    }

    SettingsContent(
        state = state,
        permissions = SettingsPermissions(
            sms = hasSmsPermission,
            notifications = hasNotificationPermission,
            battery = ignoringBattery,
        ),
        snackbarHostState = snackbarHostState,
        connectionSection = connectionSection,
        onEnabledToggled = viewModel::onEnabledToggled,
        onFieldChanged = viewModel::onFieldChanged,
        onSave = {
            viewModel.save()
            // Guardar está siempre a mano: si falla un campo, se sube hasta mostrarlo.
            if (viewModel.state.value.errors.isNotEmpty()) {
                scope.launch { connectionSection.bringIntoView() }
            }
        },
        onGrantSms = { smsPermissionLauncher.launch(Manifest.permission.RECEIVE_SMS) },
        onGrantNotifications = {
            // En versiones anteriores a Android 13 no existe este permiso y siempre figura como concedido.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            }
        },
        onExcludeBattery = {
            batteryLauncher.launch(
                Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:${context.packageName}"),
                )
            )
        },
        onRequestCode = onRequestCode,
        onOpenMessages = onOpenMessages,
        modifier = modifier,
    )
}

data class SettingsPermissions(val sms: Boolean, val notifications: Boolean, val battery: Boolean)

/** Solo el dibujo de la pantalla, sin permisos ni datos reales. */
@Composable
fun SettingsContent(
    state: SettingsFormState,
    permissions: SettingsPermissions,
    snackbarHostState: SnackbarHostState,
    connectionSection: BringIntoViewRequester,
    onEnabledToggled: (Boolean) -> Unit,
    onFieldChanged: (SettingsField, String) -> Unit,
    onSave: () -> Unit,
    onGrantSms: () -> Unit,
    onGrantNotifications: () -> Unit,
    onExcludeBattery: () -> Unit,
    onRequestCode: () -> Unit,
    onOpenMessages: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Scaffold(
        // El teclado empuja toda la pantalla, así Guardar queda visible también al escribir.
        modifier = modifier
            .fillMaxSize()
            .imePadding(),
        topBar = { AppTopBar(title = stringResource(R.string.settings_title)) },
        bottomBar = {
            BottomActionBar { PrimaryButton(stringResource(R.string.action_save), onSave) }
        },
        snackbarHost = { SnackbarHost(snackbarHostState) },
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            SectionCard(title = stringResource(R.string.section_status)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(4.dp),
                    ) {
                        Text(
                            text = stringResource(R.string.toggle_receive_send),
                            style = MaterialTheme.typography.bodyLarge,
                        )
                        Text(
                            text = stringResource(
                                if (state.enabled) R.string.status_active else R.string.status_inactive
                            ),
                            style = MaterialTheme.typography.bodyMedium,
                            color = if (state.enabled) Success else MaterialTheme.colorScheme.onSurface,
                        )
                    }
                    SoftSwitch(checked = state.enabled, onCheckedChange = onEnabledToggled)
                }
                if (state.enabled != state.appliedEnabled) {
                    Text(
                        text = stringResource(R.string.toggle_pending_hint),
                        style = MaterialTheme.typography.bodyMedium,
                        color = Warning,
                    )
                }
            }

            SectionCard(title = stringResource(R.string.section_device), bottomPadding = 4.dp) {
                InfoRow(stringResource(R.string.device_state)) { DeviceStateBadge(state.deviceEnabled) }
                InfoRow(stringResource(R.string.field_sms_device_id)) { InfoValue(state.smsDeviceId) }
                InfoRow(stringResource(R.string.field_company_id)) { InfoValue(state.companyId) }
                Column {
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    TextButton(
                        onClick = onRequestCode,
                        modifier = Modifier.heightIn(min = 48.dp),
                        shape = MaterialTheme.shapes.small,
                        colors = ButtonDefaults.textButtonColors(contentColor = TerracottaDark),
                        contentPadding = PaddingValues(0.dp),
                    ) {
                        Icon(
                            painter = painterResource(R.drawable.ic_refresh),
                            contentDescription = null,
                            modifier = Modifier.size(18.dp),
                        )
                        Spacer(Modifier.width(8.dp))
                        Text(
                            text = stringResource(R.string.action_refresh),
                            style = MaterialTheme.typography.labelMedium,
                        )
                    }
                }
            }

            SectionCard(
                title = stringResource(R.string.section_connection),
                modifier = Modifier.bringIntoViewRequester(connectionSection),
            ) {
                FormField(
                    label = stringResource(R.string.field_url),
                    value = state.url,
                    onValueChange = { onFieldChanged(SettingsField.URL, it) },
                    errorText = if (SettingsField.URL in state.errors) stringResource(R.string.error_url) else null,
                    keyboardOptions = KeyboardOptions(
                        keyboardType = KeyboardType.Uri,
                        imeAction = ImeAction.Next,
                    ),
                )
                FormField(
                    label = stringResource(R.string.field_retry_minutes),
                    value = state.retryMinutes,
                    onValueChange = { onFieldChanged(SettingsField.RETRY_MINUTES, it) },
                    errorText = if (SettingsField.RETRY_MINUTES in state.errors) {
                        stringResource(R.string.error_retry_minutes)
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(
                        keyboardType = KeyboardType.Number,
                        imeAction = ImeAction.Done,
                    ),
                )
            }

            SectionCard(title = stringResource(R.string.section_permissions)) {
                PermissionItem(
                    title = stringResource(R.string.sms_permission_title),
                    granted = permissions.sms,
                    missingText = stringResource(R.string.sms_missing),
                    actionText = stringResource(R.string.action_grant_sms),
                    onGrant = onGrantSms,
                )
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                PermissionItem(
                    title = stringResource(R.string.notification_permission_title),
                    granted = permissions.notifications,
                    missingText = stringResource(R.string.notification_missing),
                    actionText = stringResource(R.string.action_grant_notifications),
                    onGrant = onGrantNotifications,
                )
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                PermissionItem(
                    title = stringResource(R.string.battery_title),
                    granted = permissions.battery,
                    missingText = stringResource(R.string.battery_missing),
                    actionText = stringResource(R.string.action_exclude_battery),
                    onGrant = onExcludeBattery,
                )
            }

            SecondaryButton(
                text = stringResource(R.string.action_view_messages),
                onClick = onOpenMessages,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

@Composable
private fun SectionCard(
    title: String,
    modifier: Modifier = Modifier,
    bottomPadding: Dp = 16.dp,
    content: @Composable ColumnScope.() -> Unit,
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
    ) {
        Column(
            modifier = Modifier.padding(start = 16.dp, top = 16.dp, end = 16.dp, bottom = bottomPadding),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface,
            )
            content()
        }
    }
}

/** Dato de solo lectura: el nombre a la izquierda y el valor a la derecha. */
@Composable
private fun InfoRow(label: String, value: @Composable () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth().heightIn(min = 24.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyLarge,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.weight(1f),
        )
        value()
    }
}

@Composable
private fun InfoValue(value: Long?) {
    Text(
        text = value?.toString() ?: stringResource(R.string.value_not_linked),
        style = MaterialTheme.typography.labelLarge,
    )
}

/** Si el dispositivo está habilitado en Buslogix. Es independiente del interruptor de la app. */
@Composable
private fun DeviceStateBadge(enabled: Boolean?) {
    when (enabled) {
        true -> StatusBadge(stringResource(R.string.device_enabled), Success, SuccessMuted)
        false -> StatusBadge(stringResource(R.string.device_disabled), Danger, DangerMuted)
        null -> StatusBadge(stringResource(R.string.value_not_linked), WarmGray, Ivory)
    }
}

/** Un permiso con su estado. Si falta, explica la consecuencia y ofrece concederlo. */
@Composable
private fun PermissionItem(
    title: String,
    granted: Boolean,
    missingText: String,
    actionText: String,
    onGrant: () -> Unit,
) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(text = title, style = MaterialTheme.typography.bodyLarge)
            if (!granted) {
                Text(
                    text = missingText,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
        if (granted) {
            StatusBadge(stringResource(R.string.status_granted), Success, SuccessMuted)
        } else {
            StatusBadge(stringResource(R.string.status_missing), Warning, WarningMuted)
        }
    }
    if (!granted) {
        SecondaryButton(text = actionText, onClick = onGrant, modifier = Modifier.fillMaxWidth())
    }
}

private fun isSmsPermissionGranted(context: Context): Boolean =
    ContextCompat.checkSelfPermission(context, Manifest.permission.RECEIVE_SMS) ==
        PackageManager.PERMISSION_GRANTED

private fun isNotificationPermissionGranted(context: Context): Boolean =
    Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
        ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED

private fun isIgnoringBatteryOptimizations(context: Context): Boolean {
    val powerManager = context.getSystemService(PowerManager::class.java)
    return powerManager.isIgnoringBatteryOptimizations(context.packageName)
}
