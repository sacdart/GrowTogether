package com.growtogether.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.growtogether.models.DevelopmentalArea
import com.growtogether.ui.components.SectionHeader
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType
import com.growtogether.viewmodel.AppViewModel
import java.text.SimpleDateFormat
import java.util.*

/**
 * Insights tab – mirrors InsightsView.swift.
 *
 * Sections:
 *  1. Weekly metric cards (sessions, AI-guided)
 *  2. Developmental coverage progress bars
 *  3. Recent session history (last 5)
 *  4. Why this matters
 */
@Composable
fun InsightsScreen(viewModel: AppViewModel) {
    val sessions by viewModel.sessions.collectAsState()
    val digest = remember(sessions) { viewModel.weeklyDigest() }
    val recentSessions = sessions.takeLast(5).reversed()

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // ── Weekly metrics ─────────────────────────────────────────────────
        item { SectionHeader("This week") }

        item {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                MetricCardSimple(
                    icon = "📺",
                    value = "${digest.sessionCount}",
                    title = "Sessions",
                    modifier = Modifier.weight(1f)
                )
                MetricCardSimple(
                    icon = "✨",
                    value = "${digest.aiGuidedSessions}",
                    title = "AI-guided",
                    modifier = Modifier.weight(1f)
                )
                MetricCardSimple(
                    icon = "✅",
                    value = "${digest.smoothEndings}",
                    title = "Smooth ends",
                    modifier = Modifier.weight(1f)
                )
            }
        }

        // ── Developmental coverage ─────────────────────────────────────────
        item { SectionHeader("Developmental coverage") }

        item {
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
                shape = MaterialTheme.shapes.large,
                elevation = CardDefaults.cardElevation(2.dp)
            ) {
                Column(
                    modifier = Modifier.padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    val maxCount = (digest.areaBreakdown.maxOfOrNull { it.count } ?: 1).coerceAtLeast(1)

                    DevelopmentalArea.values().forEach { area ->
                        val count = digest.areaBreakdown.firstOrNull { it.area == area }?.count ?: 0
                        val progress = count.toFloat() / maxCount
                        val areaColor = GrowColors.areaColor(area)

                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Text(area.icon, modifier = Modifier.width(22.dp))
                            Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.SpaceBetween
                                ) {
                                    Text(area.label, style = GrowType.Caption.copy(fontWeight = FontWeight.Medium))
                                    Text("$count", style = GrowType.Caption)
                                }
                                LinearProgressIndicator(
                                    progress = { progress },
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(6.dp),
                                    color = areaColor,
                                    trackColor = areaColor.copy(alpha = 0.2f)
                                )
                            }
                        }
                    }
                }
            }
        }

        // ── Recent sessions ────────────────────────────────────────────────
        if (recentSessions.isNotEmpty()) {
            item { SectionHeader("Recent sessions") }

            items(recentSessions) { session ->
                Card(
                    colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
                    shape = MaterialTheme.shapes.medium,
                    elevation = CardDefaults.cardElevation(1.dp)
                ) {
                    Row(
                        modifier = Modifier.padding(12.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Text(
                            session.developmentalArea.icon,
                            modifier = Modifier.padding(top = 2.dp)
                        )
                        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                            Text(session.videoTitle, style = GrowType.CardTitle)
                            Text(
                                "${session.mode.title} · ${session.moment.title} · ${session.durationMinutes} min",
                                style = GrowType.Caption
                            )
                            Text(
                                if (session.endedSmoothly) "✅ Smooth ending" else "⚡ Quick ending",
                                style = GrowType.Caption
                            )
                        }
                        Text(
                            formatDate(session.date),
                            style = GrowType.Caption
                        )
                    }
                }
            }
        }

        // ── Why this matters ───────────────────────────────────────────────
        item {
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.PrimarySoft),
                shape = MaterialTheme.shapes.large
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text("🌱 Why this matters", style = GrowType.SectionTitle)
                    Text(
                        "Research shows that co-viewed media with clear stopping points and follow-up activities " +
                            "leads to better developmental outcomes than passive screen time. " +
                            "Every guided session with ${sessions.firstOrNull()?.childName ?: "your child"} builds habits that last.",
                        style = GrowType.Body
                    )
                }
            }
        }

        item { Spacer(Modifier.height(80.dp)) }
    }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

@Composable
private fun MetricCardSimple(
    icon: String,
    value: String,
    title: String,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
        shape = MaterialTheme.shapes.medium,
        elevation = CardDefaults.cardElevation(2.dp)
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(icon)
            Text(value, style = GrowType.MetricLarge)
            Text(title, style = GrowType.Caption)
        }
    }
}

private fun formatDate(epochMs: Long): String {
    val sdf = SimpleDateFormat("MMM d", Locale.getDefault())
    return sdf.format(Date(epochMs))
}
