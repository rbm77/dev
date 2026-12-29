package com.bmcode.smsbridge.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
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
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.bmcode.smsbridge.R
import com.bmcode.smsbridge.ui.theme.Charcoal

private const val PIN_CODE = "1125"
private const val PIN_LENGTH = 4
private const val DELETE_KEY = "⌫"

private val LogoSize = 88.dp
private val LogoRing = 6.dp

@Composable
fun PinScreen(onUnlock: () -> Unit, modifier: Modifier = Modifier) {
    var pin by rememberSaveable { mutableStateOf("") }
    var wrong by rememberSaveable { mutableStateOf(false) }

    fun onKey(key: String) {
        wrong = false
        if (key == DELETE_KEY) {
            pin = pin.dropLast(1)
            return
        }
        if (pin.length >= PIN_LENGTH) return
        pin += key
        if (pin.length == PIN_LENGTH) {
            if (pin == PIN_CODE) {
                onUnlock()
            } else {
                pin = ""
                wrong = true
            }
        }
    }

    StatusBarIcons(light = true)
    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .background(Charcoal),
    ) {
        val insets = WindowInsets.safeDrawing.asPaddingValues()
        val available = maxHeight - insets.calculateTopPadding() - insets.calculateBottomPadding()
        val roomy = available >= 680.dp
        // Si todo cabe, la hoja llega hasta abajo. Si no, la pantalla se desliza.
        val fits = available >= (430 + 60 * LocalDensity.current.fontScale).dp
        Column(
            modifier = if (fits) {
                Modifier.fillMaxSize()
            } else {
                Modifier.fillMaxSize().verticalScroll(rememberScrollState())
            },
        ) {
            Spacer(Modifier.height(insets.calculateTopPadding() + if (roomy) 128.dp else 60.dp))
            Box(if (fits) Modifier.weight(1f) else Modifier) {
                PinSheet(modifier = if (fits) Modifier.fillMaxSize() else Modifier.fillMaxWidth()) {
                    Spacer(Modifier.height(LogoSize / 2 + if (roomy) 32.dp else 20.dp))
                    Text(
                        text = stringResource(R.string.pin_title),
                        style = MaterialTheme.typography.headlineSmall,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                    Spacer(Modifier.height(if (roomy) 24.dp else 16.dp))
                    PinDots(filled = pin.length, wrong = wrong)
                    Spacer(Modifier.height(12.dp))
                    Text(
                        text = if (wrong) stringResource(R.string.pin_wrong) else "",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.error,
                    )
                    if (fits) Spacer(Modifier.weight(1f))
                    PinKeypad(keyHeight = if (roomy) 80.dp else 60.dp, onKey = ::onKey)
                }
                PinLogo(
                    Modifier
                        .align(Alignment.TopCenter)
                        .offset(y = -(LogoSize / 2 + LogoRing)),
                )
            }
        }
    }
}

/** Hoja blanca con las esquinas de arriba redondeadas. Llega hasta el borde inferior de la pantalla. */
@Composable
private fun PinSheet(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp)
    Column(
        modifier = modifier
            .background(Color.White, shape)
            .windowInsetsPadding(
                WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Bottom)
            ),
        horizontalAlignment = Alignment.CenterHorizontally,
        content = content,
    )
}

/** El ícono de la app en círculo, con un aro blanco que lo une a la hoja. */
@Composable
private fun PinLogo(modifier: Modifier = Modifier) {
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

/** Un punto por dígito, en terracota al escribirlo. Con PIN incorrecto, el contorno va en rojo. */
@Composable
private fun PinDots(filled: Int, wrong: Boolean) {
    Row(horizontalArrangement = Arrangement.spacedBy(20.dp)) {
        repeat(PIN_LENGTH) { index ->
            Box(
                modifier = if (index < filled) {
                    Modifier.size(16.dp).background(MaterialTheme.colorScheme.primary, CircleShape)
                } else {
                    val color = if (wrong) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.outline
                    Modifier.size(16.dp).border(1.5.dp, color, CircleShape)
                },
            )
        }
    }
}

/** Números grandes sin caja ni borde. */
@Composable
private fun PinKeypad(keyHeight: Dp, onKey: (String) -> Unit) {
    val keys = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", DELETE_KEY)
    Column(
        modifier = Modifier
            .widthIn(max = 380.dp)
            .padding(start = 24.dp, end = 24.dp, bottom = 16.dp),
    ) {
        keys.chunked(3).forEach { row ->
            Row(Modifier.fillMaxWidth()) {
                row.forEach { key ->
                    Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                        if (key.isNotEmpty()) {
                            PinKey(key = key, height = keyHeight, onClick = { onKey(key) })
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun PinKey(key: String, height: Dp, onClick: () -> Unit) {
    TextButton(
        onClick = onClick,
        modifier = Modifier.widthIn(min = height).heightIn(min = height),
        shape = CircleShape,
        contentPadding = PaddingValues(0.dp),
    ) {
        if (key == DELETE_KEY) {
            Icon(
                painter = painterResource(R.drawable.ic_delete_key),
                contentDescription = stringResource(R.string.pin_delete),
                tint = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        } else {
            Text(
                text = key,
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.onSurface,
            )
        }
    }
}
