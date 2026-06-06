package com.example.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.WorkspacePremium
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.Localization
import com.example.data.Badge
import com.example.data.MockData
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel

fun getLocalizedBadgeTitle(title: String, lang: String): String {
    if (lang.equals("English", ignoreCase = true)) return title
    return when(title) {
        "Phonics Champion" -> "पायनियर फोनिक्स"
        "Math Tactile" -> "गणित तज्ज्ञ"
        "Peer Contributor" -> "समूह मार्गदर्शक"
        "Storyteller Pro" -> "गोष्टकार प्रो"
        "Lab Master" -> "प्रयोगशाळा मास्टर"
        "Mentor Pro" -> "मेंटर प्रो"
        "Eco-Educator" -> "पर्यावरण रक्षक"
        "Drama in Class" -> "नाट्य प्रशिक्षण"
        "Digital Shikshak" -> "डिजिटल शिक्षक"
        "Super Shikshak" -> "सुपर शिक्षक"
        "NEP Explorer" -> "एनइपी मार्गदर्शक"
        "FLN Guru" -> "एफएलएन गुरू"
        else -> title
    }
}

@Composable
fun ProgressScreen(
    viewModel: AppViewModel
) {
    val teacher by viewModel.teacherState.collectAsState()
    val badges by viewModel.badgesList.collectAsState()
    val lang = teacher.language

    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .verticalScroll(scrollState)
            .padding(horizontal = 24.dp),
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        Spacer(modifier = Modifier.height(10.dp))

        // Title
        Column {
            Text(
                text = Localization.translate("progress_title", lang),
                fontSize = 28.sp,
                fontWeight = FontWeight.Bold,
                color = SlateDeep,
                fontFamily = FontFamily.SansSerif
            )
            Text(
                text = Localization.translate("progress_sub", lang),
                fontSize = 15.sp,
                color = SlateMuted,
                fontFamily = FontFamily.SansSerif,
                modifier = Modifier.padding(top = 2.dp)
            )
        }

        // Summary cards row
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val completedLabel = Localization.translate("progress_completed_stat", lang)
            val remainingLabel = Localization.translate("progress_remaining_stat", lang)
            val badgesLabel = Localization.translate("progress_badges_stat", lang)
            val rankLabel = Localization.translate("progress_rank_stat", lang)

            StatsCompactCard(
                stat = Localization.translate("progress_hours", lang, teacher.cpdCompleted.toString()),
                label = completedLabel,
                color = Amber,
                modifier = Modifier.weight(1f)
            )
            StatsCompactCard(
                stat = Localization.translate("progress_hours", lang, (teacher.cpdTarget - teacher.cpdCompleted).coerceAtLeast(0).toString()),
                label = remainingLabel,
                color = SlateMid,
                modifier = Modifier.weight(1f)
            )
            StatsCompactCard(
                stat = teacher.badgesEarned.toString(),
                label = badgesLabel,
                color = Leaf,
                modifier = Modifier.weight(1f)
            )
            StatsCompactCard(
                stat = "#1",
                label = rankLabel,
                color = Coral,
                modifier = Modifier.weight(1f)
            )
        }

        // Custom Canvas Bar Chart: Represents April-October hours
        Column {
            Text(
                text = Localization.translate("progress_monthly_activity", lang),
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                letterSpacing = 1.sp
            )

            Card(
                colors = CardDefaults.cardColors(containerColor = White),
                shape = RoundedCornerShape(20.dp),
                border = BorderStroke(1.dp, CreamDark),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 12.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    val months = listOf("Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct")
                    val values = listOf(2f, 3f, 4f, 5f, 6f, 4f, 4f)
                    
                    Canvas(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(180.dp)
                            .padding(top = 16.dp)
                    ) {
                        val barCount = months.size
                        val spacing = size.width / (barCount * 2 + 1)
                        val barWidth = spacing
                        val maxVal = 7f // Scale max representing maximum possible monthly credits

                        // Draw background horizontal grid lines
                        val gridLines = 4
                        for (i in 0..gridLines) {
                            val y = size.height - (i * (size.height - 30f) / gridLines) - 20f
                            drawLine(
                                color = CreamDark.copy(alpha = 0.5f),
                                start = Offset(0f, y),
                                end = Offset(size.width, y),
                                strokeWidth = 2f
                            )
                        }

                        // Draw individual bar elements with modern gradients
                        months.forEachIndexed { index, month ->
                            val value = values[index]
                            val barHeight = (value / maxVal) * (size.height - 50f)
                            val x = spacing + (index * (barWidth + spacing * 2))
                            val y = size.height - barHeight - 20f

                            // Draw rounded column bar
                            drawRoundRect(
                                brush = Brush.verticalGradient(
                                    colors = listOf(Amber, AmberTint)
                                ),
                                topLeft = Offset(x, y),
                                size = Size(barWidth, barHeight),
                                CornerRadius(16f)
                            )
                        }
                    }

                    // Render bottom label texts dynamically
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        months.forEach { month ->
                            val displayMonth = if (lang.equals("English", ignoreCase = true)) {
                                month
                            } else {
                                when(month) {
                                    "Apr" -> "एप्रि"
                                    "May" -> "मे"
                                    "Jun" -> "जून"
                                    "Jul" -> "जुलै"
                                    "Aug" -> "ऑग"
                                    "Sep" -> "सप्टें"
                                    "Oct" -> "ऑक्टो"
                                    else -> month
                                }
                            }
                            Text(
                                text = displayMonth,
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Bold,
                                color = SlateMuted,
                                textAlign = TextAlign.Center,
                                modifier = Modifier.width(36.dp)
                            )
                        }
                    }
                }
            }
        }

        // Department guidelines information row
        Card(
            colors = CardDefaults.cardColors(containerColor = SlateDeep),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            Row(
                modifier = Modifier.padding(16.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(
                    modifier = Modifier
                        .size(40.dp)
                        .clip(CircleShape)
                        .background(White.copy(alpha = 0.15f)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Info,
                        contentDescription = null,
                        tint = Amber
                    )
                }

                Spacer(modifier = Modifier.width(16.dp))

                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = Localization.translate("progress_nep_title", lang),
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                    Text(
                        text = Localization.translate("progress_nep_desc", lang, teacher.cpdCompleted.toString()),
                        fontSize = 12.sp,
                        color = Color.White.copy(alpha = 0.8f)
                    )
                }
            }
        }

        // Milestones Grid Section
        Column {
            Text(
                text = Localization.translate("progress_milestones_title", lang),
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                letterSpacing = 1.sp
            )

            // Dynamic grid list of milestones
            val chunkedBadges = badges.chunked(3)
            chunkedBadges.forEach { rowBadges ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 6.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    rowBadges.forEach { badge ->
                        BadgeCell(
                            badge = badge,
                            lang = lang,
                            modifier = Modifier.weight(1f)
                        )
                    }
                    // Filling column spacers if row is incomplete
                    if (rowBadges.size < 3) {
                        repeat(3 - rowBadges.size) {
                            Spacer(modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(80.dp))
    }
}

@Composable
fun StatsCompactCard(
    stat: String,
    label: String,
    color: Color,
    modifier: Modifier = Modifier
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(16.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = modifier
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = stat,
                fontSize = 20.sp,
                fontWeight = FontWeight.Bold,
                color = color
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = label,
                fontSize = 10.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                textAlign = TextAlign.Center,
                maxLines = 1
            )
        }
    }
}

@Composable
fun BadgeCell(badge: Badge, lang: String, modifier: Modifier = Modifier) {
    Card(
        colors = CardDefaults.cardColors(
            containerColor = if (badge.isEarned) White else Color(0xFFF9F9F9)
        ),
        border = BorderStroke(
            width = if (badge.isEarned) 1.5.dp else 1.dp,
            color = if (badge.isEarned) Amber.copy(alpha = 0.4f) else CreamDark.copy(alpha = 0.3f)
        ),
        shape = RoundedCornerShape(16.dp),
        modifier = modifier.aspectRatio(0.9f)
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            if (badge.isEarned) {
                Text(
                    text = badge.emoji,
                    fontSize = 32.sp,
                    textAlign = TextAlign.Center
                )
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = getLocalizedBadgeTitle(badge.title, lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep,
                    textAlign = TextAlign.Center,
                    maxLines = 1
                )
                Text(
                    text = Localization.translate("progress_unlocked_date", lang, badge.earnedDate ?: "Today"),
                    fontSize = 9.sp,
                    color = Leaf,
                    fontWeight = FontWeight.Bold,
                    textAlign = TextAlign.Center
                )
            } else {
                Box(
                    modifier = Modifier
                        .size(40.dp)
                        .clip(CircleShape)
                        .background(CreamDark.copy(alpha = 0.5f)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Lock,
                        contentDescription = "Locked",
                        tint = SlateMuted.copy(alpha = 0.5f),
                        modifier = Modifier.size(18.dp)
                    )
                }
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = getLocalizedBadgeTitle(badge.title, lang),
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Medium,
                    color = SlateMuted,
                    textAlign = TextAlign.Center,
                    maxLines = 1
                )
                Text(
                    text = Localization.translate("progress_requirement", lang, badge.cpdRequirement.toString()),
                    fontSize = 9.sp,
                    color = SlateMuted,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}
