package com.bmcode.smsbridge.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.RoundRect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.zIndex
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.ui.theme.Charcoal
import com.bmcode.smsbridge.ui.theme.Ivory
import com.bmcode.smsbridge.ui.theme.TerracottaLight

private val FrameRadius = 24.dp
private val ActionsSpace = 96.dp

/**
 * Lectura del QR. [camera] dibuja la imagen de la cámara a pantalla completa;
 * encima van el velo oscuro, el marco y las acciones.
 */
@Composable
fun ScanScreen(
    state: AccessUiState,
    cameraAllowed: Boolean,
    onAllowCamera: () -> Unit,
    onScanAgain: () -> Unit,
    onWriteCode: () -> Unit,
    onClose: () -> Unit,
    modifier: Modifier = Modifier,
    camera: @Composable () -> Unit,
) {
    StatusBarIcons(light = true)
    CompositionLocalProvider(LocalContentColor provides Ivory) {
        BoxWithConstraints(
            modifier = modifier
                .fillMaxSize()
                .background(Charcoal),
        ) {
            if (cameraAllowed) camera()
            val frameSize = minOf(maxWidth - 96.dp, maxHeight - 320.dp).coerceIn(140.dp, 280.dp)

            // El hueco de abajo es fijo, para que el marco no se mueva cuando cambian las acciones.
            Column(
                modifier = Modifier.fillMaxSize().padding(bottom = ActionsSpace),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                ScanHeader(onClose)
                Spacer(Modifier.weight(1f))
                if (cameraAllowed) {
                    ScanFrame(checking = state.checking, modifier = Modifier.size(frameSize))
                    Text(
                        text = stringResource(if (state.checking) R.string.access_checking else R.string.scan_hint),
                        style = MaterialTheme.typography.bodyLarge,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(start = 32.dp, top = 24.dp, end = 32.dp),
                    )
                } else {
                    CameraDenied()
                }
                Spacer(Modifier.weight(1f))
            }

            Box(Modifier.align(Alignment.BottomCenter)) {
                when {
                    !cameraAllowed -> ScanSheet {
                        PrimaryButton(stringResource(R.string.action_allow_camera), onAllowCamera)
                        WriteCodeButton(onWriteCode)
                    }

                    state.error != null -> ScanSheet {
                        Notice(accessErrorText(state.error), NoticeTone.DANGER)
                        PrimaryButton(stringResource(R.string.action_scan_again), onScanAgain)
                        WriteCodeButton(onWriteCode)
                    }

                    !state.checking -> Box(
                        Modifier
                            .windowInsetsPadding(
                                WindowInsets.safeDrawing.only(
                                    WindowInsetsSides.Horizontal + WindowInsetsSides.Bottom
                                )
                            )
                            .padding(24.dp)
                            .widthIn(max = 420.dp),
                    ) {
                        WriteCodeButton(onWriteCode)
                    }
                }
            }
        }
    }
}

@Composable
private fun WriteCodeButton(onClick: () -> Unit) {
    SecondaryButton(
        text = stringResource(R.string.action_write_code),
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
    )
}

@Composable
private fun ScanHeader(onClose: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .windowInsetsPadding(
                WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Top)
            )
            .padding(horizontal = 4.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        AppIconButton(R.drawable.ic_close, stringResource(R.string.action_close), onClose)
        Text(
            text = stringResource(R.string.scan_title),
            style = MaterialTheme.typography.titleLarge,
            modifier = Modifier.padding(start = 4.dp),
        )
    }
}

/** Marco de lectura. Él mismo oscurece todo lo que queda fuera, por eso va detrás de los textos. */
@Composable
private fun ScanFrame(checking: Boolean, modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .zIndex(-1f)
            .drawBehind {
                drawVeil()
                drawCorners()
            },
        contentAlignment = Alignment.Center,
    ) {
        if (checking) {
            Box(
                modifier = Modifier
                    .size(72.dp)
                    .background(Charcoal.copy(alpha = 0.8f), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                CircularProgressIndicator(
                    modifier = Modifier.size(36.dp),
                    color = Ivory,
                    trackColor = Color.Transparent,
                    strokeWidth = 3.dp,
                )
            }
        }
    }
}

private fun DrawScope.drawVeil() {
    // Más grande que cualquier pantalla: cubre todo desde la posición del marco.
    val reach = 10_000f
    val veil = Path().apply {
        fillType = PathFillType.EvenOdd
        addRect(Rect(-reach, -reach, reach, reach))
        addRoundRect(RoundRect(Rect(0f, 0f, size.width, size.height), CornerRadius(FrameRadius.toPx())))
    }
    drawPath(veil, Charcoal.copy(alpha = 0.72f))
}

private fun DrawScope.drawCorners() {
    val radius = FrameRadius.toPx()
    val arm = radius + 20.dp.toPx()
    val corner = Path().apply {
        moveTo(0f, arm)
        lineTo(0f, radius)
        arcTo(Rect(0f, 0f, radius * 2, radius * 2), 180f, 90f, false)
        lineTo(arm, 0f)
    }
    val stroke = Stroke(width = 4.dp.toPx(), cap = StrokeCap.Round)
    repeat(4) { turn ->
        rotate(degrees = turn * 90f) {
            drawPath(corner, TerracottaLight, style = stroke)
        }
    }
}

@Composable
private fun CameraDenied() {
    Column(
        modifier = Modifier.padding(horizontal = 32.dp).widthIn(max = 420.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_camera_off),
            contentDescription = null,
            modifier = Modifier.size(48.dp),
        )
        Text(
            text = stringResource(R.string.camera_denied_title),
            style = MaterialTheme.typography.titleLarge,
            textAlign = TextAlign.Center,
        )
        Text(
            text = stringResource(R.string.camera_denied_help),
            style = MaterialTheme.typography.bodyLarge,
            textAlign = TextAlign.Center,
        )
    }
}

/** Panel blanco que sube desde abajo con lo que se puede hacer. */
@Composable
private fun ScanSheet(content: @Composable () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(Color.White, RoundedCornerShape(topStart = 16.dp, topEnd = 16.dp))
            .windowInsetsPadding(
                WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Bottom)
            )
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Column(
            modifier = Modifier.widthIn(max = 420.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            content()
        }
    }
}
