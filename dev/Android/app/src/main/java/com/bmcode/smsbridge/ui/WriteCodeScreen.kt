package com.bmcode.smsbridge.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.bmcode.smsbridge.R

/** Alternativa al QR: el código y la dirección escritos a mano. */
@Composable
fun WriteCodeScreen(
    state: AccessUiState,
    onCodeChange: (String) -> Unit,
    onUrlChange: (String) -> Unit,
    onSubmit: () -> Unit,
    onBack: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Scaffold(
        modifier = modifier
            .fillMaxSize()
            .imePadding(),
        topBar = {
            AppTopBar(
                title = stringResource(R.string.write_code_title),
                navigationIcon = {
                    AppIconButton(R.drawable.ic_arrow_left, stringResource(R.string.action_back), onBack)
                },
            )
        },
        bottomBar = {
            BottomActionBar {
                PrimaryButton(
                    text = stringResource(if (state.checking) R.string.access_checking else R.string.action_continue),
                    onClick = onSubmit,
                    loading = state.checking,
                )
            }
        },
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = stringResource(R.string.write_code_help),
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            if (state.error != null) {
                Notice(accessErrorText(state.error), NoticeTone.DANGER)
            }
            FormField(
                label = stringResource(R.string.field_code),
                value = state.code,
                onValueChange = onCodeChange,
                errorText = if (AccessField.CODE in state.fieldErrors) stringResource(R.string.error_code) else null,
                keyboardOptions = KeyboardOptions(
                    keyboardType = KeyboardType.Number,
                    imeAction = ImeAction.Next,
                ),
            )
            FormField(
                label = stringResource(R.string.field_url),
                value = state.url,
                onValueChange = onUrlChange,
                errorText = if (AccessField.URL in state.fieldErrors) stringResource(R.string.error_url) else null,
                keyboardOptions = KeyboardOptions(
                    keyboardType = KeyboardType.Uri,
                    imeAction = ImeAction.Done,
                ),
            )
        }
    }
}

@Composable
fun accessErrorText(error: AccessError): String = stringResource(
    when (error) {
        AccessError.INVALID_CODE -> R.string.access_invalid_code
        AccessError.NO_CONNECTION -> R.string.access_no_connection
        AccessError.FAILED -> R.string.access_failed
        AccessError.UNKNOWN_QR -> R.string.access_unknown_qr
    }
)
