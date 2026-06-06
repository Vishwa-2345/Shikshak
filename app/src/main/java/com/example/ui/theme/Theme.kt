package com.example.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable

private val DarkColorScheme = darkColorScheme(
    primary = Amber,
    secondary = SlateMid,
    tertiary = Leaf,
    background = SlateDeep,
    surface = SlateDeep,
    onPrimary = White,
    onSecondary = White,
    onBackground = Cream,
    onSurface = Cream
)

private val LightColorScheme = lightColorScheme(
    primary = Amber,
    secondary = SlateDeep,
    tertiary = Leaf,
    background = Cream,
    surface = White,
    onPrimary = White,
    onSecondary = White,
    onBackground = SlateDeep,
    onSurface = SlateDeep
)

@Composable
fun MyApplicationTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme

    MaterialTheme(
        colorScheme = colorScheme,
        typography = Typography,
        content = content
    )
}
