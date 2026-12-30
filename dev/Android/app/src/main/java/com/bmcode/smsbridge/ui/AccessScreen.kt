package com.bmcode.smsbridge.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.ui.theme.Charcoal
import com.bmcode.smsbridge.ui.theme.Ivory

private val LogoSize = 88.dp
private val LogoRing = 6.dp

/**
 * Entrada a la configuración: leer el QR o escribir el código.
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
    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .background(Charcoal),
    ) {
        val insets = WindowInsets.safeDrawing.asPaddingValues()
        val headerHeight = insets.calculateTopPadding() + if (maxHeight >= 680.dp) 148.dp else 68.dp
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
            Spacer(Modifier.height(headerHeight))
            Box {
                // Llega hasta abajo si todo cabe; si no, crece y la pantalla se desliza.
                AccessSheet(
                    state = state,
                    onScan = onScan,
                    onWriteCode = onWriteCode,
                    onRetry = onRetry,
                    modifier = Modifier.heightIn(min = this@BoxWithConstraints.maxHeight - headerHeight),
                )
                AppLogo(
                    Modifier
                        .align(Alignment.TopCenter)
                        .offset(y = -(LogoSize / 2 + LogoRing)),
                )
            }
        }
        if (onCancel != null) {
            CompositionLocalProvider(LocalContentColor provides Ivory) {
                Box(Modifier.padding(top = insets.calculateTopPadding() + 8.dp, start = 4.dp)) {
                    AppIconButton(R.drawable.ic_arrow_left, stringResource(R.string.action_back), onCancel)
                }
            }
        }
    }
}

/** Hoja blanca con las esquinas de arriba redondeadas: el texto arriba y las acciones al alcance del pulgar. */
@Composable
private fun AccessSheet(
    state: AccessUiState,
    onScan: () -> Unit,
    onWriteCode: () -> Unit,
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .background(Color.White, RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp))
            .windowInsetsPadding(
                WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Bottom)
            )
            .padding(start = 24.dp, end = 24.dp, top = LogoSize / 2 + 28.dp, bottom = 24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.SpaceBetween,
    ) {
        Column(
            modifier = Modifier.widthIn(max = 420.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(
                text = stringResource(R.string.access_title),
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onSurface,
                textAlign = TextAlign.Center,
            )
            Text(
                text = stringResource(R.string.access_help),
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
        }
        Column(
            modifier = Modifier.widthIn(max = 420.dp).padding(top = 32.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            if (state.retryAt != null) {
                Notice(stringResource(R.string.access_wait, state.retryAt), NoticeTone.WARNING)
                SecondaryButton(
                    text = stringResource(R.string.action_try_again),
                    onClick = onRetry,
                    modifier = Modifier.fillMaxWidth(),
                )
            } else {
                PrimaryButton(
                    text = stringResource(R.string.action_scan_qr),
                    onClick = onScan,
                    icon = R.drawable.ic_qr_code,
                )
                SecondaryButton(
                    text = stringResource(R.string.action_write_code),
                    onClick = onWriteCode,
                    modifier = Modifier.fillMaxWidth(),
                )
            }
        }
    }
}

/** El ícono de la app en círculo, con un aro blanco que lo une a la hoja. */
@Composable
private fun AppLogo(modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .size(LogoSize + LogoRing * 2)
            .background(Color.White, CircleShape)
            .padding(LogoRing)
            .clip(CircleShape)
            .background(MaterialTheme.colorScheme.primary),
        contentAlignment = Alignment.Center,
    ) {
        // El dibujo del ícono de la app trae margen propio, por eso es más grande que el círculo.
        Image(
            painter = painterResource(R.drawable.ic_launcher_foreground),
            contentDescription = null,
            modifier = Modifier.requiredSize(LogoSize * 1.5f),
        )
    }
}
