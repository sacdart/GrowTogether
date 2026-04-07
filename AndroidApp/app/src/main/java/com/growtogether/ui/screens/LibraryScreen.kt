package com.growtogether.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.growtogether.models.*
import com.growtogether.ui.components.*
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType
import com.growtogether.viewmodel.AppViewModel

/**
 * Library tab – mirrors LibraryView.swift.
 *
 * Shows the full video catalog with:
 *  - Approach summary card
 *  - Mode selector (for launch mode)
 *  - Developmental area filters
 *  - Full filtered video list
 */
@Composable
fun LibraryScreen(viewModel: AppViewModel) {
    val profile by viewModel.profile.collectAsState()
    val recommendations by viewModel.recommendations.collectAsState()
    val selectedArea by viewModel.selectedAreaFilter.collectAsState()

    var selectedMode by remember { mutableStateOf(ParentSupportMode.LIGHT_TOUCH) }

    val filteredRecs = if (selectedArea != null)
        recommendations.filter { it.video.developmentalArea == selectedArea }
    else
        recommendations

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        // ── Blueprint summary ──────────────────────────────────────────────
        item {
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.PrimarySoft),
                shape = MaterialTheme.shapes.large
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text("📚 The GrowTogether Blueprint", style = GrowType.SectionTitle)
                    Text(
                        "Every video is chosen for a developmental area and a specific context. " +
                            "You see the why, the prompt to use, and what to do after.",
                        style = GrowType.Body
                    )
                }
            }
        }

        // ── Mode selector ──────────────────────────────────────────────────
        item { SectionHeader("Launch mode") }
        item {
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
        }

        // ── Area filters ───────────────────────────────────────────────────
        item { SectionHeader("Filter by area") }
        item {
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                // "All" pill
                ChoicePill(
                    icon = "✨",
                    label = "All",
                    selected = selectedArea == null,
                    tintColor = GrowColors.Primary
                ) { viewModel.selectAreaFilter(null) }

                DevelopmentalArea.values().forEach { area ->
                    ChoicePill(
                        icon = area.icon,
                        label = area.label,
                        selected = area == selectedArea,
                        tintColor = GrowColors.areaColor(area)
                    ) { viewModel.selectAreaFilter(area) }
                }
            }
        }

        // ── Video list ─────────────────────────────────────────────────────
        item { SectionHeader("${filteredRecs.size} videos") }

        items(filteredRecs) { card ->
            RecommendationTile(
                card = card,
                primaryActionLabel = "Watch now",
                onPrimaryAction = {
                    viewModel.startSession(selectedMode)
                    viewModel.pickRecommendation(card)
                    viewModel.setActiveTab(AppTab.SESSION)
                }
            )
        }

        item { Spacer(Modifier.height(80.dp)) }
    }
}
