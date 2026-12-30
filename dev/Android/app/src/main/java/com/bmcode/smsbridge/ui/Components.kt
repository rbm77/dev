package com.bmcode.smsbridge.ui

import android.app.Activity
import androidx.annotation.DrawableRes
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import com.bmcode.smsbridge.ui.theme.Charcoal
import com.bmcode.smsbridge.ui.theme.Danger
import com.bmcode.smsbridge.ui.theme.DangerMuted
import com.bmcode.smsbridge.ui.theme.FieldBorder
import com.bmcode.smsbridge.ui.theme.Ivory
import com.bmcode.smsbridge.ui.theme.Line
import com.bmcode.smsbridge.ui.theme.Terracotta
import com.bmcode.smsbridge.ui.theme.TerracottaMuted
import com.bmcode.smsbridge.ui.theme.Warning
import com.bmcode.smsbridge.ui.theme.WarningMuted

/** Borde fino de los botones secundarios, igual que en la web. */
val SecondaryButtonBorder = BorderStroke(1.dp, FieldBorder.copy(alpha = 0.5f))

/** Barra superior carbón, común a todas las pantallas con título. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppTopBar(
    title: String,
    navigationIcon: @Composable () -> Unit = {},
    actions: @Composable () -> Unit = {},
) {
    StatusBarIcons(light = true)
    TopAppBar(
        title = { Text(title) },
        navigationIcon = navigationIcon,
        actions = { actions() },
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = Charcoal,
            scrolledContainerColor = Charcoal,
            titleContentColor = Ivory,
            navigationIconContentColor = Ivory,
            actionIconContentColor = Ivory,
        ),
    )
}

/** Color de los íconos del sistema: claros sobre la barra carbón, oscuros sobre fondo claro. */
@Composable
fun StatusBarIcons(light: Boolean) {
    val view = LocalView.current
    SideEffect {
        val window = (view.context as? Activity)?.window ?: return@SideEffect
        WindowCompat.getInsetsController(window, view).isAppearanceLightStatusBars = !light
    }
}

@Composable
fun AppIconButton(@DrawableRes icon: Int, description: String, onClick: () -> Unit) {
    IconButton(onClick = onClick) {
        Icon(painter = painterResource(icon), contentDescription = description)
    }
}

/** Botón secundario: blanco con borde fino. */
@Composable
fun SecondaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    contentColor: Color = MaterialTheme.colorScheme.onSurface,
) {
    OutlinedButton(
        onClick = onClick,
        modifier = modifier.heightIn(min = 48.dp),
        shape = MaterialTheme.shapes.small,
        border = SecondaryButtonBorder,
        colors = ButtonDefaults.outlinedButtonColors(
            containerColor = Color.White,
            contentColor = contentColor,
        ),
        contentPadding = PaddingValues(horizontal = 16.dp),
    ) {
        Text(text)
    }
}

/** Botón principal en terracota pleno, también mientras carga. Uno por pantalla. */
@Composable
fun PrimaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    @DrawableRes icon: Int? = null,
    loading: Boolean = false,
) {
    Button(
        onClick = { if (!loading) onClick() },
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = 48.dp),
        shape = MaterialTheme.shapes.small,
    ) {
        if (loading) {
            CircularProgressIndicator(
                modifier = Modifier.size(20.dp),
                color = LocalContentColor.current,
                trackColor = Color.Transparent,
                strokeWidth = 2.dp,
            )
            Spacer(Modifier.width(12.dp))
        } else if (icon != null) {
            Icon(painter = painterResource(icon), contentDescription = null, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(12.dp))
        }
        Text(text)
    }
}

/** Barra fija abajo con la acción principal de la pantalla. */
@Composable
fun BottomActionBar(content: @Composable () -> Unit) {
    Column(modifier = Modifier.background(Color.White)) {
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
        Box(
            Modifier
                .navigationBarsPadding()
                .padding(horizontal = 16.dp, vertical = 12.dp),
        ) {
            content()
        }
    }
}

@Composable
fun FormField(
    label: String,
    value: String,
    onValueChange: (String) -> Unit,
    errorText: String?,
    keyboardOptions: KeyboardOptions,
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
        shape = MaterialTheme.shapes.small,
        modifier = Modifier.fillMaxWidth(),
    )
}

enum class NoticeTone(val contentColor: Color, val containerColor: Color) {
    WARNING(Warning, WarningMuted),
    DANGER(Danger, DangerMuted),
}

/** Aviso dentro de la pantalla. */
@Composable
fun Notice(text: String, tone: NoticeTone) {
    Text(
        text = text,
        style = MaterialTheme.typography.labelMedium,
        color = tone.contentColor,
        modifier = Modifier
            .fillMaxWidth()
            .background(tone.containerColor, MaterialTheme.shapes.small)
            .padding(horizontal = 16.dp, vertical = 12.dp),
    )
}

/** Etiqueta de estado. El ancho mínimo mantiene todas del mismo tamaño. */
@Composable
fun StatusBadge(text: String, contentColor: Color, containerColor: Color) {
    Box(
        modifier = Modifier
            .background(containerColor, CircleShape)
            .widthIn(min = 100.dp)
            .padding(horizontal = 8.dp, vertical = 4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(text = text, style = MaterialTheme.typography.labelSmall, color = contentColor)
    }
}

/** Interruptor de tonos suaves y sin borde: arena al estar desactivado, terracota claro al estar activado. */
@Composable
fun SoftSwitch(checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Switch(
        checked = checked,
        onCheckedChange = onCheckedChange,
        thumbContent = { Spacer(Modifier.size(SwitchDefaults.IconSize)) }, // Así el círculo mide igual en los dos estados.
        colors = SwitchDefaults.colors(
            checkedThumbColor = Terracotta,
            checkedTrackColor = TerracottaMuted,
            checkedBorderColor = TerracottaMuted,
            uncheckedThumbColor = Color.White,
            uncheckedTrackColor = Line,
            uncheckedBorderColor = Line,
        ),
    )
}
