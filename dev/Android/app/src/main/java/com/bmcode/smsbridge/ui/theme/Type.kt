package com.bmcode.smsbridge.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.bmcode.smsbridge.R

private val RedHatDisplay = FontFamily(
    Font(R.font.red_hat_display_semibold, FontWeight.SemiBold),
    Font(R.font.red_hat_display_bold, FontWeight.Bold),
)

private val RedHatText = FontFamily(
    Font(R.font.red_hat_text_regular, FontWeight.Normal),
    Font(R.font.red_hat_text_medium, FontWeight.Medium),
    Font(R.font.red_hat_text_semibold, FontWeight.SemiBold),
)

private fun display(size: Int, lineHeight: Int, weight: FontWeight) = TextStyle(
    fontFamily = RedHatDisplay,
    fontWeight = weight,
    fontSize = size.sp,
    lineHeight = lineHeight.sp,
)

private fun text(size: Int, lineHeight: Int, weight: FontWeight) = TextStyle(
    fontFamily = RedHatText,
    fontWeight = weight,
    fontSize = size.sp,
    lineHeight = lineHeight.sp,
)

// Red Hat Display en los títulos y Red Hat Text en el resto. Nada por debajo de 12.
val Typography = Typography(
    headlineMedium = text(32, 40, FontWeight.Normal), // números del teclado del PIN
    headlineSmall = display(24, 32, FontWeight.Bold),
    titleLarge = display(20, 28, FontWeight.Bold),
    titleMedium = display(18, 24, FontWeight.SemiBold),
    titleSmall = text(14, 20, FontWeight.SemiBold),
    bodyLarge = text(16, 24, FontWeight.Normal),
    bodyMedium = text(14, 20, FontWeight.Normal),
    bodySmall = text(12, 16, FontWeight.Medium),
    labelLarge = text(16, 24, FontWeight.Medium),
    labelMedium = text(14, 20, FontWeight.Medium),
    labelSmall = text(12, 16, FontWeight.Medium),
)
