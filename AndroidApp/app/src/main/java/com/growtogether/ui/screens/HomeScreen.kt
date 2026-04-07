package com.growtogether.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.growtogether.models.*
import com.growtogether.ui.components.*
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType
import com.growtogether.viewmodel.AppViewModel

/**
 * Home tab – mirrors HomeView.swift.
 *
 * Sections:
 *  1. Hero card (gradient)
 *  2. Metric cards (minutes + smooth endings)
 *  3. Moment selector
 *  4. Mode selector
 *  5. Top-3 recommendations
 *  6. Coach tip
 */
@Composable
fun HomeScreen(viewModel: AppViewModel) {
    val profile by viewModel.profile.collectAsState()
    val moment by viewModel.selectedMoment.collectAsState()
    val recommendations by viewModel.recommendations.collectAsState()
    val coachTip by viewModel.coachTip.collectAsState()
    val homeHeadline by viewModel.homeHeadline.collectAsState()
    val sessions by viewModel.sessions.collectAsState()
    val isRefreshing by viewModel.isRefreshing.collectAsState()

    val digest = remember(sessions) { viewModel.weeklyDigest() }

    var selectedMode by remember { mutableStateOf(ParentSupportMode.LIGHT_TOUCH) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // ── Hero card ──────────────────────────────────────────────────────
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(
                    Brush.linearGradient(listOf(GrowColors.Primary, GrowColors.Sky)),
                    shape = MaterialTheme.shapes.extraLarge
                )
                .padding(24.dp)
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text(
                    if (homeHeadline.isNotEmpty()) homeHeadline else "Hello, ${profile?.name ?: "there"} 👋",
                    style = GrowType.HeroTitle
                )
                Text(
                    "Small, curated choices. No autoplay. Always a clear stopping point.",
                    style = GrowType.Body.copy(color = Color.White.copy(alpha = 0.85f))
                )
            }
        }

        // ── Metric cards ───────────────────────────────────────────────────
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            MetricCard(
                icon = Icons.Default.WbSunny,
                value = "${digest.totalMinutes}",
                title = "Minutes this week",
                detail = "${digest.sessionCount} sessions",
                iconTint = GrowColors.Sun,
                modifier = Modifier.weight(1f)
            )
            MetricCard(
                icon = Icons.Default.Check,
                value = "${digest.smoothEndings}",
                title = "Smooth endings",
                detail = "out of ${digest.sessionCount}",
                iconTint = GrowColors.Primary,
                modifier = Modifier.weight(1f)
            )
        }

        // ── Moment selector ────────────────────────────────────────────────
        SectionHeader("What's the moment?")
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            RoutineMoment.values().forEach { m ->
                ChoicePill(
                    icon = m.icon,
                    label = m.title,
                    selected = m == moment,
                    tintColor = GrowColors.momentColor(m)
                ) { viewModel.selectMoment(m) }
            }
        }

        // ── Mode selector ──────────────────────────────────────────────────
        SectionHeader("Parent availability")
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            ParentSupportMode.values().forEach { mode ->
                ChoicePill(
                    icon = mode.icon,
                    label = mode.title,
                    selected = mode == selectedMode,
                    tintColor = GrowColors.modeColor(mode)
                ) { selectedMode = mode }
            }
        }

        // ── Recommendations ────────────────────────────────────────────────
        SectionHeader("Picks for ${profile?.name ?: "your child"}")

        if (isRefreshing) {
            Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
                CircularProgressIndicator(color = GrowColors.Primary)
            }
        } else {
            recommendations.take(3).forEach { card ->
                RecommendationTile(
                    card = card,
                    primaryActionLabel = "Start with this pick",
                    onPrimaryAction = {
                        viewModel.startSession(selectedMode)
                        viewModel.pickRecommendation(card)
                        viewModel.setActiveTab(AppTab.SESSION)
                    }
                )
            }
        }

        // ── Coach tip ──────────────────────────────────────────────────────
        if (coachTip.isNotEmpty()) {
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.PrimarySoft),
                shape = MaterialTheme.shapes.large
            ) {
                Row(
                    modifier = Modifier.padding(16.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Text("💡", fontSize = 20.sp)
                    Column {
                        Text(
                            "Parent tip",
                            style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold)
                        )
                        Text(coachTip, style = GrowType.Body)
                    }
                }
            }
        }

        Spacer(Modifier.height(80.dp)) // bottom nav clearance
    }
}
