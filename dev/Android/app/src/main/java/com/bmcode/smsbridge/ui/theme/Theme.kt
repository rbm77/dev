package com.bmcode.smsbridge.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

// Esquema fijo en modo claro. No depende del modo del sistema ni del fondo de pantalla.
private val AppColorScheme = lightColorScheme(
    primary = Terracotta,
    onPrimary = Color.White,
    primaryContainer = Ivory,
    onPrimaryContainer = Charcoal,
    inversePrimary = TerracottaLight,
    secondary = WarmGray,
    onSecondary = Color.White,
    secondaryContainer = Ivory,
    onSecondaryContainer = Charcoal,
    tertiary = Info,
    onTertiary = Color.White,
    tertiaryContainer = InfoMuted,
    onTertiaryContainer = Info,
    background = WarmWhite,
    onBackground = Charcoal,
    surface = WarmWhite,
    onSurface = Charcoal,
    surfaceVariant = Ivory,
    onSurfaceVariant = WarmGray,
    surfaceTint = Color.Transparent,
    inverseSurface = Charcoal,
    inverseOnSurface = Ivory,
    error = Danger,
    onError = Color.White,
    errorContainer = DangerMuted,
    onErrorContainer = Danger,
    outline = FieldBorder,
    outlineVariant = Line,
    surfaceBright = Color.White,
    surfaceDim = Ivory,
    surfaceContainerLowest = Color.White,
    surfaceContainerLow = Color.White,
    surfaceContainer = Color.White,
    surfaceContainerHigh = Color.White,
    surfaceContainerHighest = Linen,
)

// 8 en botones y campos, 12 en tarjetas y ventanas, 16 en paneles.
private val AppShapes = Shapes(
    extraSmall = RoundedCornerShape(8.dp),
    small = RoundedCornerShape(8.dp),
    medium = RoundedCornerShape(12.dp),
    large = RoundedCornerShape(16.dp),
    extraLarge = RoundedCornerShape(12.dp),
)

@Composable
fun SmsBridgeTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = AppColorScheme,
        shapes = AppShapes,
        typography = Typography,
        content = content
    )
}
