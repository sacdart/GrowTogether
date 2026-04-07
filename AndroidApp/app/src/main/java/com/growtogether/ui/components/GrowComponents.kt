package com.growtogether.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.growtogether.models.RecommendationSupport
import com.growtogether.models.VideoRecommendationCard
import com.growtogether.ui.theme.GrowColors
import com.growtogether.ui.theme.GrowType

// ---------------------------------------------------------------------------
// ChoicePill – mirrors ChoicePill in GrowComponents.swift
// ---------------------------------------------------------------------------

/**
 * A toggleable pill button with an icon and label.
 * Selected state: filled with tint + white text.
 * Unselected state: white background with border.
 */
@Composable
fun ChoicePill(
    icon: String,
    label: String,
    selected: Boolean,
    tintColor: Color = GrowColors.Primary,
    onClick: () -> Unit
) {
    val bg = if (selected) tintColor else Color.White
    val textColor = if (selected) Color.White else GrowColors.Ink
    val borderColor = if (selected) tintColor else GrowColors.Ink.copy(alpha = 0.2f)

    Row(
        modifier = Modifier
            .clip(RoundedCornerShape(50))
            .background(bg)
            .border(1.dp, borderColor, RoundedCornerShape(50))
            .clickable { onClick() }
            .padding(horizontal = 14.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        Text(icon, fontSize = 16.sp)
        Text(label, style = GrowType.Body.copy(color = textColor, fontWeight = FontWeight.Medium))
    }
}

// ---------------------------------------------------------------------------
// MetricCard – mirrors MetricCard in GrowComponents.swift
// ---------------------------------------------------------------------------

/**
 * A card with a large number, icon, title and detail text.
 */
@Composable
fun MetricCard(
    icon: ImageVector,
    value: String,
    title: String,
    detail: String,
    iconTint: Color = GrowColors.Primary,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        shape = RoundedCornerShape(16.dp)
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Icon(icon, contentDescription = title, tint = iconTint, modifier = Modifier.size(24.dp))
            Text(value, style = GrowType.MetricLarge)
            Text(title, style = GrowType.CardTitle)
            Text(detail, style = GrowType.Caption)
        }
    }
}

// ---------------------------------------------------------------------------
// RecommendationTile – mirrors RecommendationTile in GrowComponents.swift
// ---------------------------------------------------------------------------

/**
 * A full recommendation card showing video info, support guidance and action buttons.
 */
@Composable
fun RecommendationTile(
    card: VideoRecommendationCard,
    primaryActionLabel: String = "Start with this pick",
    secondaryActionLabel: String? = null,
    onPrimaryAction: () -> Unit,
    onSecondaryAction: (() -> Unit)? = null
) {
    val areaColor = GrowColors.areaColor(card.video.developmentalArea)

    Card(
        modifier = Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = GrowColors.Card),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        shape = RoundedCornerShape(16.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {

            // Header row: area emoji + title + AI badge
            Row(
                horizontalArrangement = Arrangement.spacedBy(10.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Thumbnail placeholder
                Box(
                    modifier = Modifier
                        .size(48.dp)
                        .clip(RoundedCornerShape(10.dp))
                        .background(areaColor.copy(alpha = 0.15f)),
                    contentAlignment = Alignment.Center
                ) {
                    Text(card.video.developmentalArea.icon, fontSize = 22.sp)
                }

                Column(modifier = Modifier.weight(1f)) {
                    Text(card.video.title, style = GrowType.CardTitle)
                    Text(
                        "${card.video.durationMinutes} min · ${card.video.sourceLabel}",
                        style = GrowType.Caption
                    )
                }

                if (card.isAIGenerated) {
                    Icon(
                        Icons.Default.AutoAwesome,
                        contentDescription = "AI guided",
                        tint = GrowColors.Primary,
                        modifier = Modifier.size(18.dp)
                    )
                }
            }

            // Reason
            Text(card.support.reason, style = GrowType.Body.copy(color = GrowColors.Ink.copy(alpha = 0.75f)))

            // Support lines
            SupportLine(
                prefix = "💬 During:",
                text = card.support.coViewPrompt
            )
            SupportLine(
                prefix = "🎨 After:",
                text = card.support.followUpActivity
            )

            // Safety note
            card.support.safetyNote?.let { note ->
                Row(
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        Icons.Default.Warning,
                        contentDescription = "Safety note",
                        tint = GrowColors.Sun,
                        modifier = Modifier.size(14.dp)
                    )
                    Text(note, style = GrowType.Caption)
                }
            }

            // Action buttons
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(
                    onClick = onPrimaryAction,
                    colors = ButtonDefaults.buttonColors(containerColor = areaColor),
                    modifier = Modifier.weight(1f)
                ) {
                    Text(primaryActionLabel, color = Color.White, fontSize = 13.sp)
                }
                if (secondaryActionLabel != null && onSecondaryAction != null) {
                    OutlinedButton(
                        onClick = onSecondaryAction,
                        modifier = Modifier.weight(1f)
                    ) {
                        Text(secondaryActionLabel, fontSize = 13.sp)
                    }
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// SupportBlock – mirrors SupportBlock in GrowComponents.swift
// ---------------------------------------------------------------------------

/**
 * An icon + title + text block used inside the session playing screen.
 */
@Composable
fun SupportBlock(
    icon: String,
    title: String,
    text: String
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = GrowColors.PrimarySoft),
        shape = RoundedCornerShape(12.dp)
    ) {
        Row(
            modifier = Modifier.padding(12.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Text(icon, fontSize = 20.sp)
            Column {
                Text(title, style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
                Text(text, style = GrowType.Body)
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

@Composable
private fun SupportLine(prefix: String, text: String) {
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        Text(prefix, style = GrowType.Caption.copy(fontWeight = FontWeight.SemiBold))
        Text(text, style = GrowType.Caption)
    }
}

// ---------------------------------------------------------------------------
// SectionHeader – convenience header used throughout screens
// ---------------------------------------------------------------------------

@Composable
fun SectionHeader(title: String, modifier: Modifier = Modifier) {
    Text(title, style = GrowType.SectionTitle, modifier = modifier)
}
