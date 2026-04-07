package com.growtogether.ui.screens

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.growtogether.models.*
import com.growtogether.ui.components.*
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType
import com.growtogether.viewmodel.AppViewModel

/**
 * Session tab – mirrors SessionView.swift.
 *
 * States:
 *  1. Empty  – no active session
 *  2. Choices – session started, no video picked
 *  3. Playing – video selected, watching
 *  4. Countdown – 8-second ending countdown
 *  5. Complete – session finished
 */
@Composable
fun SessionScreen(viewModel: AppViewModel) {
    val currentSession by viewModel.currentSession.collectAsState()
    val completionSummary by viewModel.completionSummary.collectAsState()

    when {
        completionSummary != null -> CompletionState(
            summary = completionSummary!!,
            onHome = {
                viewModel.dismissCompletionSummary()
                viewModel.setActiveTab(AppTab.HOME)
            },
            onStartAnother = {
                viewModel.dismissCompletionSummary()
            }
        )

        currentSession == null -> EmptySessionState(
            onStartSession = { mode -> viewModel.startSession(mode) }
        )

        currentSession!!.countdownSeconds != null -> CountdownState(
            session = currentSession!!,
            onFinishSmooth = { viewModel.finishSession(endedSmoothly = true) },
            onCancel = { viewModel.cancelSession() }
        )

        currentSession!!.selectedRecommendation != null -> PlayingState(
            session = currentSession!!,
            onEndAfter = { viewModel.beginEndingFlow() },
            onEndNow = { viewModel.finishSession(endedSmoothly = false) },
            onReopen = { viewModel.reopenChoices() }
        )

        else -> ChoiceState(
            session = currentSession!!,
            onPick = { card -> viewModel.pickRecommendation(card) },
            onCancel = { viewModel.cancelSession() }
        )
    }
}

// ---------------------------------------------------------------------------
// 1. Empty state
// ---------------------------------------------------------------------------

@Composable
private fun EmptySessionState(onStartSession: (ParentSupportMode) -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(20.dp)
            .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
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
                Text("▶️", fontSize = 36.sp)
                Text("Start a guided session", style = GrowType.HeroTitle)
                Text(
                    "Your child sees only 3 choices. You stay in control.",
                    style = GrowType.Body.copy(color = Color.White.copy(alpha = 0.85f))
                )
            }
        }

        SectionHeader("Choose your support level")

        ParentSupportMode.values().forEach { mode ->
            Card(
                colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
                elevation = CardDefaults.cardElevation(2.dp),
                shape = MaterialTheme.shapes.large
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(10.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(mode.icon, fontSize = 24.sp)
                        Column {
                            Text(mode.title, style = GrowType.CardTitle)
                            Text(mode.description, style = GrowType.Caption)
                        }
                    }
                    Button(
                        onClick = { onStartSession(mode) },
                        colors = ButtonDefaults.buttonColors(containerColor = GrowColors.modeColor(mode)),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Start as ${mode.title}", color = Color.White)
                    }
                }
            }
        }
        Spacer(Modifier.height(80.dp))
    }
}

// ---------------------------------------------------------------------------
// 2. Choice state
// ---------------------------------------------------------------------------

@Composable
private fun ChoiceState(
    session: ActiveSession,
    onPick: (VideoRecommendationCard) -> Unit,
    onCancel: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        // Mode + Moment badges
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Badge(session.mode.title, GrowColors.modeColor(session.mode))
            Badge(session.moment.title, GrowColors.momentColor(session.moment))
        }

        Text("Pick one for ${session.mode.title.lowercase()} time 👇", style = GrowType.SectionTitle)

        session.availableChoices.forEach { card ->
            RecommendationTile(
                card = card,
                primaryActionLabel = "Pick this one",
                onPrimaryAction = { onPick(card) }
            )
        }

        TextButton(onClick = onCancel, modifier = Modifier.align(Alignment.CenterHorizontally)) {
            Text("Cancel session", color = GrowColors.Berry)
        }
        Spacer(Modifier.height(80.dp))
    }
}

// ---------------------------------------------------------------------------
// 3. Playing state
// ---------------------------------------------------------------------------

@Composable
private fun PlayingState(
    session: ActiveSession,
    onEndAfter: () -> Unit,
    onEndNow: () -> Unit,
    onReopen: () -> Unit
) {
    val rec = session.selectedRecommendation!!
    val areaColor = GrowColors.areaColor(rec.video.developmentalArea)

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // Player placeholder
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(200.dp)
                .clip(RoundedCornerShape(16.dp))
                .background(Brush.linearGradient(listOf(areaColor, GrowColors.Sky))),
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text(rec.video.developmentalArea.icon, fontSize = 48.sp)
                Text("Now watching", style = GrowType.Body.copy(color = Color.White))
            }
        }

        Text(rec.video.title, style = GrowType.SectionTitle)
        Text(
            "${rec.video.sourceLabel} · ${rec.video.durationMinutes} min",
            style = GrowType.Caption
        )
        Text(rec.support.reason, style = GrowType.Body.copy(color = GrowColors.Ink.copy(0.75f)))

        SupportBlock(icon = "💬", title = "During the video", text = rec.support.coViewPrompt)
        SupportBlock(icon = "🎨", title = "After the video", text = rec.support.followUpActivity)

        // Action buttons
        Button(
            onClick = onEndAfter,
            colors = ButtonDefaults.buttonColors(containerColor = GrowColors.Primary),
            modifier = Modifier.fillMaxWidth()
        ) { Text("End after this video", color = Color.White) }

        OutlinedButton(onClick = onEndNow, modifier = Modifier.fillMaxWidth()) {
            Text("End now")
        }

        TextButton(onClick = onReopen, modifier = Modifier.align(Alignment.CenterHorizontally)) {
            Text("Choose a different pick")
        }
        Spacer(Modifier.height(80.dp))
    }
}

// ---------------------------------------------------------------------------
// 4. Countdown state
// ---------------------------------------------------------------------------

@Composable
private fun CountdownState(
    session: ActiveSession,
    onFinishSmooth: () -> Unit,
    onCancel: () -> Unit
) {
    val remaining = session.countdownSeconds ?: 8
    val progress by animateFloatAsState(
        targetValue = remaining / 8f,
        label = "countdown_progress"
    )

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        Text("⏳ Last video", style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
        Spacer(Modifier.height(16.dp))
        Text(remaining.toString(), style = GrowType.CountdownLarge)
        Spacer(Modifier.height(12.dp))
        LinearProgressIndicator(
            progress = { progress },
            modifier = Modifier.fillMaxWidth(),
            color = GrowColors.Primary
        )
        Spacer(Modifier.height(16.dp))
        Text(
            session.transitionMessage,
            style = GrowType.Body.copy(textAlign = TextAlign.Center),
            textAlign = TextAlign.Center
        )
        Spacer(Modifier.height(24.dp))
        TextButton(onClick = onCancel) { Text("Cancel", color = GrowColors.Berry) }
    }
}

// ---------------------------------------------------------------------------
// 5. Completion state
// ---------------------------------------------------------------------------

@Composable
private fun CompletionState(
    summary: com.growtogether.models.CompletedSessionSummary,
    onHome: () -> Unit,
    onStartAnother: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Spacer(Modifier.height(24.dp))
        Icon(Icons.Default.Star, contentDescription = null, tint = GrowColors.Sun, modifier = Modifier.size(60.dp))
        Text("Session complete! 🎉", style = GrowType.SectionTitle, textAlign = TextAlign.Center)
        Text(summary.title, style = GrowType.Body.copy(color = GrowColors.Ink.copy(0.7f)), textAlign = TextAlign.Center)

        SupportBlock(icon = "🎨", title = "What to do next", text = summary.followUpActivity)
        SupportBlock(icon = "💬", title = "Conversation starter", text = summary.coViewPrompt)

        if (summary.usedAIGuidance) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("✨", fontSize = 14.sp)
                Text("AI-personalised guidance was used", style = GrowType.Caption)
            }
        }

        val endLabel = if (summary.endedSmoothly) "✅ Ended smoothly" else "⚡ Ended quickly"
        Text(endLabel, style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))

        Button(
            onClick = onHome,
            colors = ButtonDefaults.buttonColors(containerColor = GrowColors.Primary),
            modifier = Modifier.fillMaxWidth()
        ) { Text("Back to Home", color = Color.White) }

        OutlinedButton(onClick = onStartAnother, modifier = Modifier.fillMaxWidth()) {
            Text("Start another session")
        }
        Spacer(Modifier.height(80.dp))
    }
}

// ---------------------------------------------------------------------------
// Local helper
// ---------------------------------------------------------------------------

@Composable
private fun Badge(label: String, color: Color) {
    Surface(
        color = color.copy(alpha = 0.15f),
        shape = RoundedCornerShape(50)
    ) {
        Text(
            label,
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
            style = GrowType.Caption.copy(color = color, fontWeight = FontWeight.SemiBold)
        )
    }
}
