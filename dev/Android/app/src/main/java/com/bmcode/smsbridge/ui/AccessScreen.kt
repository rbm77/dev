package com.bmcode.smsbridge.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.ui.theme.Charcoal
import com.bmcode.smsbridge.ui.theme.Ivory

/** Parte de la franja carbón que queda detrás de la tarjeta. */
private val CardOverlap = 48.dp

/** Más altos que en las demás pantallas: aquí son lo único que hay que tocar. */
private val ButtonHeight = 56.dp

/**
 * Entrada a la configuración: leer el QR o digitar el código. Mismo diseño que la entrada de la
 * web: franja carbón con el nombre y una tarjeta apoyada en ella con el título y las acciones.
 * [onCancel] solo existe cuando se pide otro código desde la configuración, para poder volver a ella.
 */
@Composable
fun AccessScreen(
    state: AccessUiState,
    onScan: () -> Unit,
    onWriteCode: () -> Unit,
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
    onCancel: (() -> Unit)? = null,
) {
    StatusBarIcons(light = true)
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .verticalScroll(rememberScrollState()),
    ) {
        val topInset = WindowInsets.safeDrawing.asPaddingValues().calculateTopPadding()
        val bandHeight = topInset + 232.dp
        Box(Modifier.fillMaxWidth().height(bandHeight).background(Charcoal))
        Column(
            modifier = Modifier
                .align(Alignment.TopCenter)
                .windowInsetsPadding(
                    WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Bottom)
                )
                .widthIn(max = 448.dp)
                .padding(horizontal = 16.dp),
        ) {
            Box(Modifier.fillMaxWidth().height(bandHeight - CardOverlap).padding(top = topInset)) {
                Text(
                    text = stringResource(R.string.app_name),
                    style = MaterialTheme.typography.headlineSmall,
                    color = Ivory,
                    modifier = Modifier.align(Alignment.BottomStart).padding(start = 8.dp, bottom = 40.dp),
                )
            }
            AccessCard(state, onScan, onWriteCode, onRetry)
            Spacer(Modifier.height(24.dp))
        }
        if (onCancel != null) {
            CompositionLocalProvider(LocalContentColor provides Ivory) {
                Box(Modifier.padding(top = topInset + 8.dp, start = 4.dp)) {
                    AppIconButton(R.drawable.ic_arrow_left, stringResource(R.string.action_back), onCancel)
                }
            }
        }
    }
}

@Composable
private fun AccessCard(
    state: AccessUiState,
    onScan: () -> Unit,
    onWriteCode: () -> Unit,
    onRetry: () -> Unit,
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.large,
        color = Color.White,
        shadowElevation = 2.dp,
    ) {
        Column(Modifier.padding(horizontal = 24.dp, vertical = 32.dp)) {
            Text(
                text = stringResource(R.string.access_title),
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onSurface,
            )
            if (state.retryAt == null) {
                Text(
                    text = stringResource(R.string.access_help),
                    style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(top = 12.dp),
                )
            }
            Spacer(Modifier.height(40.dp))
            Column(verticalArrangement = Arrangement.spacedBy(16.dp)) {
                if (state.retryAt != null) {
                    Notice(stringResource(R.string.access_wait, state.retryAt), NoticeTone.WARNING)
                    SecondaryButton(
                        text = stringResource(R.string.action_try_again),
                        onClick = onRetry,
                        modifier = Modifier.fillMaxWidth().heightIn(min = ButtonHeight),
                    )
                } else {
                    PrimaryButton(
                        text = stringResource(R.string.action_scan_qr),
                        onClick = onScan,
                        modifier = Modifier.heightIn(min = ButtonHeight),
                        icon = R.drawable.ic_qr_code,
                    )
                    SecondaryButton(
                        text = stringResource(R.string.action_write_code),
                        onClick = onWriteCode,
                        modifier = Modifier.fillMaxWidth().heightIn(min = ButtonHeight),
                    )
                }
            }
        }
    }
}
