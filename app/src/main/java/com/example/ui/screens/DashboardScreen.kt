package com.example.ui.screens

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.Localization
import com.example.data.Module
import com.example.data.Teacher
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel

@Composable
fun DashboardScreen(
    viewModel: AppViewModel,
    onNavigateToAsk: () -> Unit,
    onNavigateToCluster: () -> Unit,
    onNavigateToMirror: () -> Unit,
    onNavigateToProgress: () -> Unit
) {
    val teacher by viewModel.teacherState.collectAsState()
    val modules by viewModel.modulesList.collectAsState()
    val isOffline by viewModel.isOfflineMode.collectAsState()
    val lang = teacher.language

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding(),
        contentPadding = PaddingValues(bottom = 90.dp)
    ) {
        // 1. Sleek Header
        item {
            DashboardHeader(teacher, isOffline, lang)
        }

        // 2. Offline banner warning
        if (isOffline) {
            item {
                OfflineAlertBanner(lang)
            }
        }

        // 3. CPD Progress Ring Card
        item {
            CPDProgressCard(teacher, lang)
        }

        // 4. Today's Challenge Segment
        item {
            val challengeModule = modules.firstOrNull { !it.isCompleted } ?: modules.first()
            TodaysChallengeCard(challengeModule, lang) {
                viewModel.completeModule(challengeModule.id)
            }
        }

        // 5. Quick Actions Grid
        item {
            QuickActionsSection(
                lang,
                onNavigateToAsk,
                onNavigateToCluster,
                onNavigateToMirror,
                onNavigateToProgress
            )
        }

        // 6. Recent Micro-Modules horizontal scroll Row
        item {
            RecentModulesSection(modules = modules, lang = lang) { module ->
                viewModel.completeModule(module.id)
            }
        }

        // 7. DIKSHA Sync Banner
        item {
            DikshaSyncBanner(lang)
        }
    }
}

@Composable
fun DashboardHeader(teacher: Teacher, isOffline: Boolean, lang: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 16.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape)
                    .background(
                        brush = Brush.linearGradient(
                            colors = listOf(Amber, AmberLight)
                        )
                    ),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = teacher.name.take(2).uppercase(),
                    fontSize = 18.sp,
                    fontWeight = FontWeight.Bold,
                    color = White
                )
            }
            Spacer(modifier = Modifier.width(12.dp))
            Column {
                Text(
                    text = Localization.translate("dash_greetings", lang, teacher.name),
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep
                )
                Text(
                    text = teacher.school.ifEmpty { "Default School" },
                    fontSize = 12.sp,
                    color = SlateMuted,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }

        Box {
            IconButton(
                onClick = {},
                modifier = Modifier
                    .clip(CircleShape)
                    .background(White)
                    .size(40.dp)
            ) {
                Icon(
                    imageVector = Icons.Outlined.Notifications,
                    contentDescription = Localization.translate("dash_notifications", lang),
                    tint = SlateDeep
                )
            }
            Box(
                modifier = Modifier
                    .size(10.dp)
                    .clip(CircleShape)
                    .background(if (isOffline) SlateMuted else Leaf)
                    .align(Alignment.TopEnd)
                    .offset(x = (-4).dp, y = 4.dp)
            )
        }
    }
}

@Composable
fun OfflineAlertBanner(lang: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = CoralTint),
        shape = RoundedCornerShape(12.dp),
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 8.dp)
    ) {
        Row(
            modifier = Modifier.padding(12.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Icon(Icons.Default.CloudOff, contentDescription = "Offline Mode", tint = Coral)
            Text(
                text = Localization.translate("dash_offline_warning", lang),
                fontSize = 13.sp,
                fontWeight = FontWeight.Medium,
                color = Coral
            )
        }
    }
}

@Composable
fun CPDProgressCard(teacher: Teacher, lang: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(24.dp),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 8.dp)
            .testTag("cpd_progress_card")
    ) {
        Row(
            modifier = Modifier.padding(20.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            CPDProgressRing(
                completed = teacher.cpdCompleted,
                target = teacher.cpdTarget,
                lang = lang,
                modifier = Modifier.size(110.dp)
            )

            Spacer(modifier = Modifier.width(20.dp))

            Column(
                modifier = Modifier.weight(1f)
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(
                        text = Localization.translate("dash_cpd_target", lang),
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                        color = SlateDeep
                    )
                }

                Spacer(modifier = Modifier.height(8.dp))
                
                val progressFraction = teacher.cpdCompleted.toFloat() / teacher.cpdTarget.toFloat()
                LinearProgressIndicator(
                    progress = progressFraction,
                    color = Amber,
                    trackColor = CreamDark,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(8.dp)
                        .clip(RoundedCornerShape(4.dp))
                )

                Spacer(modifier = Modifier.height(12.dp))

                val remainingHrs = (teacher.cpdTarget - teacher.cpdCompleted).coerceAtLeast(0)
                Text(
                    text = Localization.translate("progress_remaining_stat", lang) + ": " + 
                            Localization.translate("progress_hours", lang, remainingHrs.toString()),
                    fontSize = 13.sp,
                    color = SlateMuted,
                    fontWeight = FontWeight.Medium
                )
                
                Spacer(modifier = Modifier.height(4.dp))
                
                Row(
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text(
                        text = Localization.translate("dash_unlocked_badges", lang) + ": 🏅 ${teacher.badgesEarned}",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = Leaf
                    )
                }
            }
        }
    }
}

@Composable
fun CPDProgressRing(
    completed: Int,
    target: Int,
    lang: String,
    modifier: Modifier = Modifier
) {
    val angleTarget = (completed.toFloat() / target.toFloat() * 360f).coerceIn(0f, 360f)
    
    val animatedAngle by animateFloatAsState(
        targetValue = angleTarget,
        animationSpec = tween(1500, easing = EaseOutCubic),
        label = "angle"
    )

    Box(
        modifier = modifier,
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val strokeWidth = 10.dp.toPx()
            val innerSize = size.minDimension - strokeWidth
            
            drawArc(
                color = SlateDeep.copy(alpha = 0.08f),
                startAngle = 0f,
                sweepAngle = 360f,
                useCenter = false,
                style = Stroke(width = strokeWidth)
            )

            drawArc(
                color = Amber,
                startAngle = -90f,
                sweepAngle = animatedAngle,
                style = Stroke(width = strokeWidth, cap = androidx.compose.ui.graphics.StrokeCap.Round),
                size = Size(innerSize, innerSize),
                useCenter = false,
                topLeft = Offset(strokeWidth / 2, strokeWidth / 2)
            )
        }

        Column(
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = "$completed/$target",
                fontSize = 18.sp,
                fontWeight = FontWeight.ExtraBold,
                color = SlateDeep,
                textAlign = TextAlign.Center
            )
            Text(
                text = Localization.translate("progress_hours", lang, "").replace(" ", "").trim(),
                fontSize = 10.sp,
                color = SlateMuted,
                fontWeight = FontWeight.Medium,
                textAlign = TextAlign.Center
            )
        }
    }
}

@Composable
fun TodaysChallengeCard(module: Module, lang: String, onComplete: () -> Unit) {
    var isCompleted by remember { mutableStateOf(false) }

    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(20.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 8.dp)
            .testTag("challenge_card")
    ) {
        Column(
            modifier = Modifier.padding(16.dp)
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier.fillMaxWidth()
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .clip(CircleShape)
                            .background(Amber)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = Localization.translate("dash_todays_challenge", lang),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = Amber,
                        letterSpacing = 0.5.sp
                    )
                }
                
                Surface(
                    color = LeafTint,
                    shape = RoundedCornerShape(6.dp)
                ) {
                    Text(
                        text = Localization.translate("dash_duration", lang, module.duration.replace(" mins", "").replace(" min", "").trim()),
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = Leaf,
                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(12.dp))

            Text(
                text = if (lang.equals("English", ignoreCase = true)) module.titleEn else module.title,
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold,
                color = SlateDeep
            )

            Spacer(modifier = Modifier.height(12.dp))

            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                SubjectBadge(module.subject)
                GradeBadge(module.grade)
            }

            Spacer(modifier = Modifier.height(16.dp))

            if (!isCompleted && !module.isCompleted) {
                Button(
                    onClick = {
                        isCompleted = true
                        onComplete()
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = SlateDeep),
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(Localization.translate("dash_complete_module_btn", lang), fontWeight = FontWeight.Bold, color = White)
                }
            } else {
                Surface(
                    color = LeafTint,
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Row(
                        modifier = Modifier.padding(12.dp),
                        horizontalArrangement = Arrangement.Center,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(Icons.Default.Check, contentDescription = null, tint = Leaf)
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = Localization.translate("dash_module_completed", lang),
                            color = Leaf,
                            fontWeight = FontWeight.Bold,
                            fontSize = 14.sp
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun QuickActionsSection(
    lang: String,
    onNavigateToAsk: () -> Unit,
    onNavigateToCluster: () -> Unit,
    onNavigateToMirror: () -> Unit,
    onNavigateToProgress: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 12.dp)
    ) {
        Text(
            text = Localization.translate("dash_quick_actions", lang),
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            color = SlateMuted,
            letterSpacing = 1.sp
        )

        Spacer(modifier = Modifier.height(12.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            QuickActionItem(
                title = Localization.translate("dash_action_ask", lang),
                icon = Icons.Default.Hearing,
                color = Amber,
                modifier = Modifier.weight(1f).testTag("action_ask_ai"),
                onClick = onNavigateToAsk
            )
            QuickActionItem(
                title = Localization.translate("dash_action_mirror", lang),
                icon = Icons.Default.CameraAlt,
                color = SlateMid,
                modifier = Modifier.weight(1f).testTag("action_classroom_mirror"),
                onClick = onNavigateToMirror
            )
        }

        Spacer(modifier = Modifier.height(16.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            QuickActionItem(
                title = Localization.translate("dash_action_cluster", lang),
                icon = Icons.Default.Group,
                color = Leaf,
                modifier = Modifier.weight(1f).testTag("action_peer_cluster"),
                onClick = onNavigateToCluster
            )
            QuickActionItem(
                title = Localization.translate("dash_action_progress", lang),
                icon = Icons.Default.BarChart,
                color = Coral,
                modifier = Modifier.weight(1f).testTag("action_progress"),
                onClick = onNavigateToProgress
            )
        }
    }
}

@Composable
fun QuickActionItem(
    title: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    color: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(16.dp),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        modifier = modifier.clickable(onClick = onClick)
    ) {
        Column(
            modifier = Modifier.padding(16.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(40.dp)
                    .clip(CircleShape)
                    .background(color.copy(alpha = 0.12f)),
                contentAlignment = Alignment.Center
            ) {
                Icon(imageVector = icon, contentDescription = title, tint = color)
            }
            Spacer(modifier = Modifier.height(12.dp))
            Text(
                text = title,
                fontSize = 14.sp,
                fontWeight = FontWeight.Bold,
                color = SlateDeep
            )
        }
    }
}

@Composable
fun RecentModulesSection(
    modules: List<Module>,
    lang: String,
    onCompleteModule: (Module) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 12.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 24.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = Localization.translate("dash_recent_modules", lang),
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                letterSpacing = 1.sp
            )
        }

        Spacer(modifier = Modifier.height(12.dp))

        LazyRow(
            contentPadding = PaddingValues(horizontal = 24.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            items(modules) { module ->
                ModuleCardCompact(module, lang) {
                    onCompleteModule(module)
                }
            }
        }
    }
}

@Composable
fun ModuleCardCompact(module: Module, lang: String, onComplete: () -> Unit) {
    var completedLocally by remember { mutableStateOf(module.isCompleted) }
    
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(16.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier
            .width(260.dp)
            .height(180.dp)
    ) {
        Column(
            modifier = Modifier
                .padding(16.dp)
                .fillMaxSize(),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Column {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    SubjectBadge(module.subject)
                    
                    Surface(
                        color = AmberTint,
                        shape = RoundedCornerShape(4.dp)
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)
                        ) {
                            Icon(Icons.Default.Star, contentDescription = null, tint = Amber, modifier = Modifier.size(10.dp))
                            Spacer(modifier = Modifier.width(2.dp))
                            Text(module.rating.toString(), fontSize = 10.sp, fontWeight = FontWeight.Bold, color = Amber)
                        }
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))

                Text(
                    text = if (lang.equals("English", ignoreCase = true)) module.titleEn else module.title,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "⏳ " + Localization.translate("dash_duration", lang, module.duration.replace(" mins", "").replace(" min", "").trim()),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Medium,
                    color = SlateMuted
                )

                if (completedLocally || module.isCompleted) {
                    Surface(
                        color = LeafTint,
                        shape = RoundedCornerShape(8.dp)
                    ) {
                        Text(
                            text = Localization.translate("dash_module_completed", lang),
                            color = Leaf,
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                        )
                    }
                } else {
                    Button(
                        onClick = {
                            completedLocally = true
                            onComplete()
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = Amber),
                        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 2.dp),
                        shape = RoundedCornerShape(8.dp),
                        modifier = Modifier.height(30.dp)
                    ) {
                        Text(
                            text = if (lang.equals("English", ignoreCase = true)) "Play" else "सुरू करा",
                            fontSize = 11.sp,
                            color = White,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun DikshaSyncBanner(lang: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = SlateDeep),
        shape = RoundedCornerShape(16.dp),
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 24.dp, vertical = 12.dp)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier.weight(1f)
            ) {
                Box(
                    modifier = Modifier
                        .size(40.dp)
                        .clip(CircleShape)
                        .background(White.copy(alpha = 0.15f)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(imageVector = Icons.Default.Link, contentDescription = "DIKSHA", tint = White)
                }
                Spacer(modifier = Modifier.width(16.dp))
                Column {
                    Text(
                        text = Localization.translate("dash_diksha_sync", lang),
                        color = White,
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = Localization.translate("dash_diksha_desc", lang),
                        color = White.copy(alpha = 0.7f),
                        fontSize = 12.sp
                    )
                }
            }
        }
    }
}

@Composable
fun SubjectBadge(subject: String) {
    Surface(
        color = when (subject) {
            "Maths" -> Color(0xFFE8F0FE)
            "Hindi" -> Color(0xFFFCE8E6)
            "EVS" -> Color(0xFFE6F4EA)
            else -> CreamDark
        },
        shape = RoundedCornerShape(6.dp)
    ) {
        Text(
            text = subject,
            color = when (subject) {
                "Maths" -> Color(0xFF1A73E8)
                "Hindi" -> Color(0xFFD93025)
                "EVS" -> Color(0xFF137333)
                else -> SlateDeep
            },
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
        )
    }
}

@Composable
fun GradeBadge(grade: String) {
    Surface(
        color = CreamDark.copy(alpha = 0.5f),
        shape = RoundedCornerShape(6.dp)
    ) {
        Text(
            text = grade,
            color = SlateDeep,
            fontSize = 11.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
        )
    }
}
