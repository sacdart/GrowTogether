package com.growtogether.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.growtogether.models.DevelopmentalArea
import com.growtogether.models.ParentSupportMode
import com.growtogether.models.RoutineMoment

// ---------------------------------------------------------------------------
// Brand colors – mirrors GrowTheme.swift
// ---------------------------------------------------------------------------

object GrowColors {
    val Primary      = Color(0xFF28955A)   // growPrimary
    val PrimarySoft  = Color(0xFFDEF5ED)   // growPrimarySoft
    val Sun          = Color(0xFFFAC959)   // growSun
    val Sky          = Color(0xFFB3D9FA)   // growSky
    val Berry        = Color(0xFFD47598)   // growBerry
    val Ink          = Color(0xFF243A43)   // growInk
    val Paper        = Color(0xFFFAF7F0)   // growPaper
    val Card         = Color(0xFFFFFFFF)   // growCard

    // Developmental area accent colors
    fun areaColor(area: DevelopmentalArea): Color = when (area) {
        DevelopmentalArea.LANGUAGE   -> Primary
        DevelopmentalArea.EMOTION    -> Berry
        DevelopmentalArea.COUNTING   -> Color(0xFFFF9800)  // orange
        DevelopmentalArea.CALMING    -> Color(0xFF3F51B5)  // indigo
        DevelopmentalArea.CREATIVITY -> Color(0xFFE91E63)  // pink
        DevelopmentalArea.MOVEMENT   -> Color(0xFF2196F3)  // blue
        DevelopmentalArea.SCIENCE    -> Color(0xFF009688)  // teal / mint
    }

    // Mode accent colors
    fun modeColor(mode: ParentSupportMode): Color = when (mode) {
        ParentSupportMode.FULL_CO_VIEWING     -> Primary
        ParentSupportMode.LIGHT_TOUCH         -> Color(0xFFFF9800)  // orange
        ParentSupportMode.GUIDED_INDEPENDENT  -> Color(0xFF3F51B5)  // indigo
    }

    // Moment accent colors
    fun momentColor(moment: RoutineMoment): Color = when (moment) {
        RoutineMoment.BUSY_HOME  -> Sun
        RoutineMoment.BEDTIME    -> Color(0xFF3F51B5)  // indigo
        RoutineMoment.TRAVEL     -> Color(0xFF2196F3)  // blue
        RoutineMoment.CALM_DOWN  -> Color(0xFF009688)  // mint
    }
}

// ---------------------------------------------------------------------------
// Material3 color scheme
// ---------------------------------------------------------------------------

private val LightColorScheme = lightColorScheme(
    primary          = GrowColors.Primary,
    onPrimary        = Color.White,
    primaryContainer = GrowColors.PrimarySoft,
    onPrimaryContainer = GrowColors.Ink,
    secondary        = GrowColors.Sun,
    onSecondary      = GrowColors.Ink,
    background       = GrowColors.Paper,
    onBackground     = GrowColors.Ink,
    surface          = GrowColors.Card,
    onSurface        = GrowColors.Ink,
    surfaceVariant   = GrowColors.PrimarySoft,
    onSurfaceVariant = GrowColors.Ink
)

// ---------------------------------------------------------------------------
// Typography helpers (not a full type scale – kept simple)
// ---------------------------------------------------------------------------

object GrowType {
    val HeroTitle = TextStyle(fontSize = 26.sp, fontWeight = FontWeight.Bold, color = Color.White)
    val SectionTitle = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.SemiBold, color = GrowColors.Ink)
    val CardTitle = TextStyle(fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = GrowColors.Ink)
    val Body = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.Normal, color = GrowColors.Ink)
    val Caption = TextStyle(fontSize = 12.sp, fontWeight = FontWeight.Normal, color = GrowColors.Ink.copy(alpha = 0.6f))
    val MetricLarge = TextStyle(fontSize = 32.sp, fontWeight = FontWeight.Bold, color = GrowColors.Ink)
    val CountdownLarge = TextStyle(fontSize = 48.sp, fontWeight = FontWeight.Bold, color = GrowColors.Ink)
}

// ---------------------------------------------------------------------------
// Theme entry point
// ---------------------------------------------------------------------------

@Composable
fun GrowTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = LightColorScheme,
        content = content
    )
}
