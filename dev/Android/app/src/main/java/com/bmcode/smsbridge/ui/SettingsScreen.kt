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
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.relocation.BringIntoViewRequester
import androidx.compose.foundation.relocation.bringIntoViewRequester
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.domain.ActivationResult
import com.bmcode.smsbridge.ui.theme.Success
import com.bmcode.smsbridge.ui.theme.Warning
import kotlinx.coroutines.launch

@Composable
fun SettingsScreen(
    viewModel: SettingsViewModel,
    onOpenMessages: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val state by viewModel.state.collectAsState()
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val connectionSection = remember { BringIntoViewRequester() }
    val snackbarHostState = remember { SnackbarHostState() }
    val savedMessage = stringResource(R.string.settings_saved)
    val invalidSettingsMessage = stringResource(R.string.enable_error_settings)
    val missingPermissionMessage = stringResource(R.string.enable_error_permission)

    var hasSmsPermission by remember { mutableStateOf(isSmsPermissionGranted(context)) }
    var ignoringBattery by remember { mutableStateOf(isIgnoringBatteryOptimizations(context)) }
    var showApiKey by rememberSaveable { mutableStateOf(false) }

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
                ActivationResult.InvalidSettings -> invalidSettingsMessage
                ActivationResult.MissingPermission -> missingPermissionMessage
                ActivationResult.Enabled -> null
            }
            if (message != null) snackbarHostState.showSnackbar(message)
            viewModel.onEnableErrorShown()
        }
    }

    Scaffold(
        // El teclado empuja toda la pantalla, así Guardar queda visible también al escribir.
        modifier = modifier
            .fillMaxSize()
            .imePadding(),
        topBar = { AppTopBar(title = stringResource(R.string.settings_title)) },
        bottomBar = {
            SaveBar(
                onSave = {
                    viewModel.save()
                    // Guardar está siempre a mano: si falla un campo, se sube hasta mostrarlo.
                    if (viewModel.state.value.errors.isNotEmpty()) {
                        scope.launch { connectionSection.bringIntoView() }
                    }
                },
            )
        },
        snackbarHost = { SnackbarHost(snackbarHostState) },
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            SectionCard(title = stringResource(R.string.section_status)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(4.dp),
                    ) {
                        Text(
                            text = stringResource(R.string.toggle_receive_send),
                            style = MaterialTheme.typography.bodyLarge,
                        )
                        Text(
                            text = if (state.enabled) {
                                stringResource(R.string.status_active)
                            } else {
                                stringResource(R.string.status_inactive)
                            },
                            style = MaterialTheme.typography.bodyMedium,
                            color = if (state.enabled) {
                                Success
                            } else {
                                MaterialTheme.colorScheme.onSurface
                            },
                        )
                    }
                    SoftSwitch(checked = state.enabled, onCheckedChange = viewModel::onEnabledToggled)
                }
                if (state.enabled != state.appliedEnabled) {
                    Text(
                        text = stringResource(R.string.toggle_pending_hint),
                        style = MaterialTheme.typography.bodyMedium,
                        color = Warning,
                    )
                }
            }

            SectionCard(
                title = stringResource(R.string.section_connection),
                modifier = Modifier.bringIntoViewRequester(connectionSection),
            ) {
                FormField(
                    label = stringResource(R.string.field_url),
                    value = state.url,
                    onValueChange = { viewModel.onFieldChanged(SettingsField.URL, it) },
                    errorText = if (SettingsField.URL in state.errors) {
                        stringResource(R.string.error_url)
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(
                        keyboardType = KeyboardType.Uri,
                        imeAction = ImeAction.Next,
                    ),
                )

                FormField(
                    label = stringResource(R.string.field_api_key),
                    value = state.apiKey,
                    onValueChange = { viewModel.onFieldChanged(SettingsField.API_KEY, it) },
                    errorText = if (SettingsField.API_KEY in state.errors) {
                        stringResource(R.string.error_api_key)
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next),
                    visualTransformation = if (showApiKey) {
                        VisualTransformation.None
                    } else {
                        PasswordVisualTransformation()
                    },
                    trailingIcon = {
                        AppIconButton(
                            icon = if (showApiKey) R.drawable.ic_eye_off else R.drawable.ic_eye,
                            description = stringResource(
                                if (showApiKey) R.string.hide_api_key else R.string.show_api_key
                            ),
                            onClick = { showApiKey = !showApiKey },
                        )
                    },
                )

                FormField(
                    label = stringResource(R.string.field_company_id),
                    value = state.companyId,
                    onValueChange = { viewModel.onFieldChanged(SettingsField.COMPANY_ID, it) },
                    errorText = if (SettingsField.COMPANY_ID in state.errors) {
                        stringResource(R.string.error_company_id)
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(
                        keyboardType = KeyboardType.Number,
                        imeAction = ImeAction.Next,
                    ),
                )

                FormField(
                    label = stringResource(R.string.field_retry_minutes),
                    value = state.retryMinutes,
                    onValueChange = { viewModel.onFieldChanged(SettingsField.RETRY_MINUTES, it) },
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
                StatusLine(
                    title = stringResource(R.string.sms_permission_title),
                    ok = hasSmsPermission,
                    okText = stringResource(R.string.status_granted),
                    missingText = stringResource(R.string.status_missing),
                )
                if (!hasSmsPermission) {
                    SecondaryButton(
                        text = stringResource(R.string.action_grant_sms),
                        onClick = { smsPermissionLauncher.launch(Manifest.permission.RECEIVE_SMS) },
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    StatusLine(
                        title = stringResource(R.string.notification_permission_title),
                        ok = hasNotificationPermission,
                        okText = stringResource(R.string.status_granted),
                        missingText = stringResource(R.string.notification_missing),
                    )
                    if (!hasNotificationPermission) {
                        SecondaryButton(
                            text = stringResource(R.string.action_grant_notifications),
                            onClick = {
                                notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                            },
                            modifier = Modifier.fillMaxWidth(),
                        )
                    }
                }
            }

            SectionCard(title = stringResource(R.string.section_battery)) {
                StatusLine(
                    title = stringResource(R.string.battery_title),
                    ok = ignoringBattery,
                    okText = stringResource(R.string.battery_excluded),
                    missingText = stringResource(R.string.battery_not_excluded),
                )
                if (!ignoringBattery) {
                    SecondaryButton(
                        text = stringResource(R.string.action_exclude_battery),
                        onClick = {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                Uri.parse("package:${context.packageName}"),
                            )
                            batteryLauncher.launch(intent)
                        },
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
            }

            SecondaryButton(
                text = stringResource(R.string.action_view_messages),
                onClick = onOpenMessages,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

/** Barra fija con la única acción principal de la pantalla. */
@Composable
private fun SaveBar(onSave: () -> Unit) {
    Column(modifier = Modifier.background(Color.White)) {
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
        Button(
            onClick = onSave,
            modifier = Modifier
                .navigationBarsPadding()
                .padding(horizontal = 16.dp, vertical = 12.dp)
                .fillMaxWidth()
                .heightIn(min = 48.dp),
            shape = MaterialTheme.shapes.small,
        ) {
            Text(stringResource(R.string.action_save))
        }
    }
}

@Composable
private fun SectionCard(
    title: String,
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit,
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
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

@Composable
private fun FormField(
    label: String,
    value: String,
    onValueChange: (String) -> Unit,
    errorText: String?,
    keyboardOptions: KeyboardOptions,
    visualTransformation: VisualTransformation = VisualTransformation.None,
    trailingIcon: (@Composable () -> Unit)? = null,
) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        label = { Text(label) },
        isError = errorText != null,
        supportingText = if (errorText != null) {
            { Text(errorText) }
        } else {
            null
        },
        singleLine = true,
        keyboardOptions = keyboardOptions,
        visualTransformation = visualTransformation,
        trailingIcon = trailingIcon,
        shape = MaterialTheme.shapes.small,
        modifier = Modifier.fillMaxWidth(),
    )
}

@Composable
private fun StatusLine(title: String, ok: Boolean, okText: String, missingText: String) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(text = title, style = MaterialTheme.typography.bodyLarge)
        Text(
            text = if (ok) okText else missingText,
            style = MaterialTheme.typography.bodyMedium,
            color = if (ok) Success else MaterialTheme.colorScheme.error,
        )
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
