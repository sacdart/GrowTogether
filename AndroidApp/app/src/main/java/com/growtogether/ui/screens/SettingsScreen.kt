package com.growtogether.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.growtogether.models.InterestTag
import com.growtogether.ui.components.SectionHeader
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType
import com.growtogether.viewmodel.AppViewModel

/**
 * Settings tab – mirrors SettingsView.swift.
 *
 * Sections:
 *  1. Child profile summary
 *  2. Safety principles
 *  3. Actions (refresh + destructive reset)
 */
@Composable
fun SettingsScreen(viewModel: AppViewModel) {
    val profile by viewModel.profile.collectAsState()
    var showResetConfirm by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // ── Child profile ──────────────────────────────────────────────────
        profile?.let { p ->
            SectionHeader("Child profile")
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
                shape = MaterialTheme.shapes.large,
                elevation = CardDefaults.cardElevation(2.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    SettingsRow("Name", p.name)
                    SettingsRow("Age", "${p.age} years")
                    SettingsRow("Home language", p.homeLanguage)
                    SettingsRow("Screen habit", p.screenHabit.label)
                    SettingsRow("Interests", p.interests.joinToString(", ") { it.label })
                    if (p.commonMoments.isNotEmpty()) {
                        SettingsRow("Moments", p.commonMoments.joinToString(", ") { it.title })
                    }
                    if (p.emotionalPatterns.isNotEmpty()) {
                        SettingsRow("Patterns", p.emotionalPatterns.joinToString(", ") { it.label })
                    }
                }
            }
        }

        // ── Safety principles ──────────────────────────────────────────────
        SectionHeader("Safety principles")
        Card(
            colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
            shape = MaterialTheme.shapes.large,
            elevation = CardDefaults.cardElevation(2.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                val principles = listOf(
                    "Collect as little child data as possible",
                    "Avoid ads, third-party tracking, and engagement-first design",
                    "Explain recommendations in simple parent language",
                    "Do not label children diagnostically",
                    "Every session has an explicit, clear stopping point"
                )
                principles.forEach { principle ->
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Icon(Icons.Default.Check, contentDescription = null, tint = GrowColors.Primary, modifier = Modifier.size(18.dp))
                        Text(principle, style = GrowType.Body)
                    }
                }
            }
        }

        // ── Actions ────────────────────────────────────────────────────────
        SectionHeader("Actions")

        Button(
            onClick = { viewModel.refreshRecommendations() },
            colors = ButtonDefaults.buttonColors(containerColor = GrowColors.Primary),
            modifier = Modifier.fillMaxWidth()
        ) {
            Icon(Icons.Default.Refresh, contentDescription = null, tint = Color.White)
            Spacer(Modifier.width(8.dp))
            Text("Refresh recommendations", color = Color.White)
        }

        OutlinedButton(
            onClick = { showResetConfirm = true },
            colors = ButtonDefaults.outlinedButtonColors(contentColor = GrowColors.Berry),
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Reset all data")
        }

        Spacer(Modifier.height(80.dp))
    }

    // ── Confirm dialog ─────────────────────────────────────────────────────
    if (showResetConfirm) {
        AlertDialog(
            onDismissRequest = { showResetConfirm = false },
            title = { Text("Reset all data?") },
            text = { Text("This will delete the child profile and all session history. This cannot be undone.") },
            confirmButton = {
                TextButton(onClick = {
                    viewModel.resetAllData()
                    showResetConfirm = false
                }) {
                    Text("Reset", color = GrowColors.Berry)
                }
            },
            dismissButton = {
                TextButton(onClick = { showResetConfirm = false }) { Text("Cancel") }
            }
        )
    }
}

// ---------------------------------------------------------------------------
// Local helper
// ---------------------------------------------------------------------------

@Composable
private fun SettingsRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(label, style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
        Text(value, style = GrowType.Caption, color = GrowColors.Ink.copy(0.7f))
    }
}
