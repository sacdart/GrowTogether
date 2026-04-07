package com.growtogether.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.growtogether.models.*
import com.growtogether.ui.components.ChoicePill
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType

/**
 * Onboarding flow – mirrors OnboardingView.swift.
 * Single scrollable card-based form to collect the child's profile.
 */
@Composable
fun OnboardingScreen(onComplete: (ChildProfile) -> Unit) {
    // Form state
    var name by remember { mutableStateOf("") }
    var age by remember { mutableStateOf(3) }
    var language by remember { mutableStateOf("English") }
    var selectedInterests by remember { mutableStateOf(setOf<InterestTag>()) }
    var selectedMoments by remember { mutableStateOf(setOf<RoutineMoment>()) }
    var selectedPatterns by remember { mutableStateOf(setOf<EmotionalPattern>()) }
    var screenHabit by remember { mutableStateOf(ScreenHabit.MODERATE) }

    val canCreate = name.isNotBlank() && selectedInterests.isNotEmpty()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp),
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        // ── Hero Card ──────────────────────────────────────────────────────
        Surface(
            color = GrowColors.Primary,
            shape = MaterialTheme.shapes.extraLarge
        ) {
            Column(
                modifier = Modifier.padding(24.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text("🌱", fontSize = 40.sp)
                Text(
                    "Welcome to GrowTogether",
                    style = GrowType.HeroTitle
                )
                Text(
                    "Thoughtful screen time for ages 2–6. Curated videos, no autoplay, always with a clear stopping point.",
                    style = GrowType.Body.copy(color = Color.White.copy(alpha = 0.85f))
                )
            }
        }

        // ── Profile Card ──────────────────────────────────────────────────
        OnboardingCard(title = "About your child") {
            OutlinedTextField(
                value = name,
                onValueChange = { name = it },
                label = { Text("Child's name") },
                singleLine = true,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words),
                modifier = Modifier.fillMaxWidth()
            )

            OutlinedTextField(
                value = language,
                onValueChange = { language = it },
                label = { Text("Home language") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier.fillMaxWidth()
            ) {
                Text("Age: $age", style = GrowType.Body.copy(fontWeight = FontWeight.SemiBold))
                Row {
                    TextButton(onClick = { if (age > 2) age-- }) { Text("−") }
                    TextButton(onClick = { if (age < 6) age++ }) { Text("+") }
                }
            }
        }

        // ── Interests Card ────────────────────────────────────────────────
        OnboardingCard(title = "What does ${if (name.isBlank()) "your child" else name} love?") {
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                InterestTag.values().forEach { tag ->
                    ChoicePill(
                        icon = tag.icon,
                        label = tag.label,
                        selected = tag in selectedInterests
                    ) {
                        selectedInterests = if (tag in selectedInterests)
                            selectedInterests - tag else selectedInterests + tag
                    }
                }
            }
        }

        // ── Moments & Patterns Card ────────────────────────────────────────
        OnboardingCard(title = "When do you usually use screens?") {
            Text("Routine moments", style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                RoutineMoment.values().forEach { moment ->
                    ChoicePill(
                        icon = moment.icon,
                        label = moment.title,
                        selected = moment in selectedMoments
                    ) {
                        selectedMoments = if (moment in selectedMoments)
                            selectedMoments - moment else selectedMoments + moment
                    }
                }
            }

            Spacer(Modifier.height(8.dp))
            Text("Behavioral patterns (optional)", style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                EmotionalPattern.values().forEach { pattern ->
                    ChoicePill(
                        icon = "•",
                        label = pattern.label,
                        selected = pattern in selectedPatterns
                    ) {
                        selectedPatterns = if (pattern in selectedPatterns)
                            selectedPatterns - pattern else selectedPatterns + pattern
                    }
                }
            }
        }

        // ── Screen Habit Card ──────────────────────────────────────────────
        OnboardingCard(title = "How much screen time per day?") {
            ScreenHabit.values().forEach { habit ->
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    RadioButton(
                        selected = screenHabit == habit,
                        onClick = { screenHabit = habit }
                    )
                    Spacer(Modifier.width(8.dp))
                    Column {
                        Text(habit.label, style = GrowType.Body.copy(fontWeight = FontWeight.Medium))
                        Text(habit.detail, style = GrowType.Caption)
                    }
                }
            }
        }

        // ── Create Button ──────────────────────────────────────────────────
        Button(
            onClick = {
                onComplete(
                    ChildProfile(
                        name = name.trim(),
                        age = age,
                        interests = selectedInterests.toList(),
                        homeLanguage = language.trim(),
                        screenHabit = screenHabit,
                        emotionalPatterns = selectedPatterns.toList(),
                        commonMoments = selectedMoments.toList()
                    )
                )
            },
            enabled = canCreate,
            modifier = Modifier
                .fillMaxWidth()
                .height(52.dp),
            colors = ButtonDefaults.buttonColors(containerColor = GrowColors.Primary)
        ) {
            Text(
                "Create Guided Plan",
                fontSize = 16.sp,
                fontWeight = FontWeight.Bold,
                color = Color.White,
                textAlign = TextAlign.Center
            )
        }
    }
}

// ---------------------------------------------------------------------------
// Local helper
// ---------------------------------------------------------------------------

@Composable
private fun OnboardingCard(
    title: String,
    content: @Composable ColumnScope.() -> Unit
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
        shape = MaterialTheme.shapes.extraLarge,
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column(
            modifier = Modifier.padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(title, style = GrowType.SectionTitle)
            content()
        }
    }
}
