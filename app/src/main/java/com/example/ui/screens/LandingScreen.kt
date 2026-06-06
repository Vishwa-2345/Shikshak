package com.example.ui.screens

import androidx.compose.animation.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import com.example.core.Localization
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel

@Composable
fun LandingScreen(
    viewModel: AppViewModel,
    onNavigateToSignIn: () -> Unit,
    onNavigateToRegister: () -> Unit,
    onNavigateToDashboard: () -> Unit
) {
    val isOnboardingCompleted by viewModel.isOnboardingCompleted.collectAsState()
    val teacher by viewModel.teacherState.collectAsState()
    val selectedLanguageName by viewModel.selectedLanguageName.collectAsState()

    val lang = if (isOnboardingCompleted) teacher.language else selectedLanguageName.ifEmpty { "English" }

    var showDemoDialog by remember { mutableStateOf(false) }
    var selectedFeatureDetail by remember { mutableStateOf<String?>(null) }

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding(),
        contentPadding = PaddingValues(bottom = 50.dp)
    ) {
        // 1. Sleek Header/Navbar
        item {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp, vertical = 16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Logo & Title
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(36.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(Amber),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.School,
                            contentDescription = "Logo",
                            tint = White,
                            modifier = Modifier.size(20.dp)
                        )
                    }
                    Column {
                        Text(
                            text = Localization.translate("app_title", lang),
                            fontSize = 18.sp,
                            fontWeight = FontWeight.ExtraBold,
                            color = SlateDeep,
                            letterSpacing = (-0.5).sp
                        )
                        Text(
                            text = "Shikshak-Setu",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = Amber,
                            letterSpacing = 0.5.sp
                        )
                    }
                }

                // CTA Button in Header
                if (isOnboardingCompleted) {
                    Button(
                        onClick = onNavigateToDashboard,
                        colors = ButtonDefaults.buttonColors(containerColor = SlateDeep),
                        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 6.dp),
                        shape = RoundedCornerShape(8.dp),
                        modifier = Modifier.testTag("nav_dash_btn")
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Text(
                                text = Localization.translate("landing_dash_btn", lang),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = White
                            )
                            Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null, modifier = Modifier.size(12.dp), tint = White)
                        }
                    }
                } else {
                    Button(
                        onClick = onNavigateToSignIn,
                        colors = ButtonDefaults.buttonColors(containerColor = Amber),
                        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 6.dp),
                        shape = RoundedCornerShape(8.dp),
                        modifier = Modifier.testTag("nav_signin_btn")
                    ) {
                        Text(
                            text = Localization.translate("landing_login", lang),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = White
                        )
                    }
                }
            }
        }

        // 2. Hero Section
        item {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp, vertical = 20.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                // Animated glowing vector bridge
                Box(
                    modifier = Modifier
                        .size(140.dp)
                        .padding(bottom = 12.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Canvas(modifier = Modifier.fillMaxSize()) {
                        val path = Path().apply {
                            moveTo(size.width * 0.15f, size.height * 0.75f)
                            quadraticTo(
                                size.width * 0.5f, size.height * 0.25f,
                                size.width * 0.85f, size.height * 0.75f
                            )
                            moveTo(size.width * 0.05f, size.height * 0.7f)
                            lineTo(size.width * 0.95f, size.height * 0.7f)
                        }
                        
                        // Draw glow back
                        drawCircle(
                            brush = Brush.radialGradient(
                                colors = listOf(AmberLight.copy(alpha = 0.2f), Color.Transparent),
                                center = Offset(size.width * 0.5f, size.height * 0.5f),
                                radius = size.width * 0.5f
                            )
                        )
                        
                        drawPath(
                            path = path,
                            color = Amber,
                            style = Stroke(width = 8f, cap = androidx.compose.ui.graphics.StrokeCap.Round)
                        )
                        
                        // Supports
                        drawLine(
                            color = Amber,
                            start = Offset(size.width * 0.3f, size.height * 0.52f),
                            end = Offset(size.width * 0.3f, size.height * 0.7f),
                            strokeWidth = 6f
                        )
                        drawLine(
                            color = Amber,
                            start = Offset(size.width * 0.7f, size.height * 0.52f),
                            end = Offset(size.width * 0.7f, size.height * 0.7f),
                            strokeWidth = 6f
                        )
                    }
                }

                Text(
                    text = Localization.translate("landing_hero", lang),
                    fontSize = 32.sp,
                    lineHeight = 38.sp,
                    fontWeight = FontWeight.ExtraBold,
                    color = SlateDeep,
                    textAlign = TextAlign.Center,
                    fontFamily = FontFamily.SansSerif,
                    modifier = Modifier.testTag("landing_hero_title")
                )

                Spacer(modifier = Modifier.height(10.dp))

                Text(
                    text = Localization.translate("landing_sub", lang),
                    fontSize = 15.sp,
                    lineHeight = 22.sp,
                    color = SlateMuted,
                    textAlign = TextAlign.Center,
                    fontFamily = FontFamily.SansSerif,
                    modifier = Modifier.padding(horizontal = 12.dp)
                )

                Spacer(modifier = Modifier.height(24.dp))

                // Hero CTAs
                if (isOnboardingCompleted) {
                    Column(
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Card(
                            colors = CardDefaults.cardColors(containerColor = LeafTint),
                            shape = RoundedCornerShape(12.dp),
                            modifier = Modifier.fillMaxWidth(0.9f)
                        ) {
                            Row(
                                modifier = Modifier.padding(12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.Center
                            ) {
                                Icon(Icons.Default.CheckCircle, contentDescription = null, tint = Leaf, modifier = Modifier.size(16.dp))
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    text = Localization.translate("landing_welcome_back", lang, teacher.name),
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = Leaf
                                )
                            }
                        }

                        Button(
                            onClick = onNavigateToDashboard,
                            colors = ButtonDefaults.buttonColors(containerColor = Amber),
                            shape = RoundedCornerShape(14.dp),
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(52.dp)
                                .testTag("landing_goto_dash_btn")
                        ) {
                            Text(
                                text = Localization.translate("landing_dash_btn", lang),
                                fontSize = 16.sp,
                                fontWeight = FontWeight.Bold,
                                color = White
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null)
                        }
                    }
                } else {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Button(
                            onClick = onNavigateToSignIn,
                            colors = ButtonDefaults.buttonColors(containerColor = Amber),
                            shape = RoundedCornerShape(14.dp),
                            modifier = Modifier
                                .weight(1f)
                                .height(52.dp)
                                .testTag("landing_signin_btn")
                        ) {
                            Text(
                                text = Localization.translate("landing_sign_in", lang),
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Bold,
                                color = White
                            )
                        }

                        OutlinedButton(
                            onClick = onNavigateToRegister,
                            shape = RoundedCornerShape(14.dp),
                            border = BorderStroke(1.5.dp, SlateDeep),
                            colors = ButtonDefaults.outlinedButtonColors(contentColor = SlateDeep),
                            modifier = Modifier
                                .weight(1f)
                                .height(52.dp)
                                .testTag("landing_register_btn")
                        ) {
                            Text(
                                text = Localization.translate("landing_register", lang),
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Bold,
                                color = SlateDeep
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(14.dp))

                // Watch Demo Trigger Row
                Row(
                    modifier = Modifier
                        .clip(RoundedCornerShape(8.dp))
                        .clickable { showDemoDialog = true }
                        .padding(horizontal = 12.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.PlayCircle,
                        contentDescription = "Play",
                        tint = Coral,
                        modifier = Modifier.size(20.dp)
                    )
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                        text = Localization.translate("landing_watch_demo", lang),
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = Coral
                    )
                }
            }
        }

        // 3. THE CHALLENGE Card
        item {
            Card(
                colors = CardDefaults.cardColors(containerColor = CoralTint),
                shape = RoundedCornerShape(24.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp, vertical = 12.dp)
            ) {
                Column(
                    modifier = Modifier.padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Icon(Icons.Default.Info, contentDescription = null, tint = Coral)
                        Text(
                            text = Localization.translate("landing_challenge_title", lang),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = Coral,
                            letterSpacing = 1.sp
                        )
                    }

                    Text(
                        text = Localization.translate("landing_challenge_text", lang),
                        fontSize = 16.sp,
                        lineHeight = 24.sp,
                        fontWeight = FontWeight.Bold,
                        color = SlateDeep
                    )
                    
                    Text(
                        text = Localization.translate("landing_challenge_desc", lang),
                        fontSize = 13.sp,
                        lineHeight = 18.sp,
                        color = SlateMid
                    )

                    // Mini counters row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(top = 8.dp),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Column {
                            Text("₹3,200 Cr+", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = Coral)
                            Text(Localization.translate("landing_govt_spend", lang), fontSize = 11.sp, color = SlateMuted)
                        }
                        Column {
                            Text("< 12%", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = Coral)
                            Text(Localization.translate("landing_cpd_completion", lang), fontSize = 11.sp, color = SlateMuted)
                        }
                        Column {
                            Text("NEP 2020", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = Leaf)
                            Text(Localization.translate("landing_nep_compliant", lang), fontSize = 11.sp, color = SlateMuted)
                        }
                    }
                }
            }
        }

        // 4. Pillars Header
        item {
            Text(
                text = Localization.translate("landing_three_pillars", lang),
                fontSize = 18.sp,
                fontWeight = FontWeight.ExtraBold,
                color = SlateDeep,
                modifier = Modifier.padding(start = 24.dp, top = 24.dp, bottom = 4.dp),
                letterSpacing = 1.sp
            )
            Text(
                text = Localization.translate("landing_three_pillars_sub", lang),
                fontSize = 13.sp,
                color = SlateMuted,
                modifier = Modifier.padding(start = 24.dp, bottom = 14.dp)
            )
        }

        // Column of blocks representing the three pillars
        item {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                // Pillar 1
                PillarCard(
                    title = Localization.translate("landing_pillar1_title", lang),
                    description = Localization.translate("landing_pillar1_desc", lang),
                    icon = Icons.Default.Translate,
                    color = Amber,
                    bg = AmberTint
                )

                // Pillar 2
                PillarCard(
                    title = Localization.translate("landing_pillar2_title", lang),
                    description = Localization.translate("landing_pillar2_desc", lang),
                    icon = Icons.Default.LocationOn,
                    color = Leaf,
                    bg = LeafTint
                )

                // Pillar 3
                PillarCard(
                    title = Localization.translate("landing_pillar3_title", lang),
                    description = Localization.translate("landing_pillar3_desc", lang),
                    icon = Icons.Default.CheckCircle,
                    color = Coral,
                    bg = CoralTint
                )
            }
        }

        // 5. Interactive Explore Hub
        item {
            Text(
                text = Localization.translate("landing_explore_title", lang),
                fontSize = 18.sp,
                fontWeight = FontWeight.ExtraBold,
                color = SlateDeep,
                modifier = Modifier.padding(start = 24.dp, top = 32.dp, bottom = 4.dp),
                letterSpacing = 1.sp
            )
            Text(
                text = Localization.translate("landing_explore_sub", lang),
                fontSize = 13.sp,
                color = SlateMuted,
                modifier = Modifier.padding(start = 24.dp, bottom = 14.dp)
            )
        }

        // Quick explore grids
        item {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 24.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    ExploreItemCard(
                        title = Localization.translate("landing_explore_skills", lang),
                        desc = Localization.translate("landing_explore_skills_desc", lang),
                        modifier = Modifier
                            .weight(1f)
                            .clickable { selectedFeatureDetail = "skills" }
                    )
                    ExploreItemCard(
                        title = Localization.translate("landing_explore_resources", lang),
                        desc = Localization.translate("landing_explore_resources_desc", lang),
                        modifier = Modifier
                            .weight(1f)
                            .clickable { selectedFeatureDetail = "resources" }
                    )
                }

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    ExploreItemCard(
                        title = Localization.translate("landing_explore_community", lang),
                        desc = Localization.translate("landing_explore_community_desc", lang),
                        modifier = Modifier
                            .weight(1f)
                            .clickable { selectedFeatureDetail = "community" }
                    )
                    ExploreItemCard(
                        title = Localization.translate("landing_explore_archive", lang),
                        desc = Localization.translate("landing_explore_archive_desc", lang),
                        modifier = Modifier
                            .weight(1f)
                            .clickable { selectedFeatureDetail = "architecture" }
                    )
                }
            }
        }
    }

    // Interactive Demo Video Dialog
    if (showDemoDialog) {
        Dialog(onDismissRequest = { showDemoDialog = false }) {
            Card(
                colors = CardDefaults.cardColors(containerColor = White),
                shape = RoundedCornerShape(24.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp)
            ) {
                Column(
                    modifier = Modifier.padding(20.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "📺 SHIKSHAK-SETU DEMO",
                            fontSize = 16.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep
                        )
                        IconButton(onClick = { showDemoDialog = false }) {
                            Icon(Icons.Default.Close, contentDescription = "Close", tint = SlateMuted)
                        }
                    }

                    // Simulated Video Frame
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .aspectRatio(16f / 9f)
                            .clip(RoundedCornerShape(12.dp))
                            .background(SlateDeep),
                        contentAlignment = Alignment.Center
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Icon(
                                imageVector = Icons.Default.PlayArrow,
                                contentDescription = "Play button",
                                tint = Amber,
                                modifier = Modifier.size(56.dp)
                            )
                            Spacer(modifier = Modifier.height(8.dp))
                            Text(
                                text = "Simulating Walkthrough Video...",
                                fontSize = 12.sp,
                                color = Cream,
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }

                    Text(
                        text = "How it resolves Teacher Professional Growth:",
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = SlateDeep,
                        modifier = Modifier.align(Alignment.Start)
                    )

                    Column(
                        verticalArrangement = Arrangement.spacedBy(8.dp),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        BulletPoint("1. Choose native regional languages instantly.")
                        BulletPoint("2. Receive Gemini-customized syllabus lesson games.")
                        BulletPoint("3. Submit classroom snapshots to earn rewards.")
                        BulletPoint("4. Collaborate with actual CRC peer clusters offline.")
                    }

                    Button(
                        onClick = {
                            showDemoDialog = false
                            if (isOnboardingCompleted) onNavigateToDashboard() else onNavigateToSignIn()
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = Amber),
                        shape = RoundedCornerShape(12.dp),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text(text = if (isOnboardingCompleted) "Enter App" else "Start Journey", fontWeight = FontWeight.Bold, color = White)
                    }
                }
            }
        }
    }

    // Detail Popups for Quick Explore Hub
    selectedFeatureDetail?.let { feature ->
        Dialog(onDismissRequest = { selectedFeatureDetail = null }) {
            Card(
                colors = CardDefaults.cardColors(containerColor = White),
                shape = RoundedCornerShape(20.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp)
            ) {
                Column(
                    modifier = Modifier.padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    val info = when (feature) {
                        "skills" -> Triple(
                            "🎓 SKILL TESTS",
                            "Pedagogical scenario tests designed for real classroom situations. Instead of learning by rot, teachers are tested on interactive scenarios (e.g., how they handle multi-grade teaching, visual representations of mathematical fractions), giving instant score updates.",
                            Amber
                        )
                        "resources" -> Triple(
                            "✨ RESOURCE HUB",
                            "Contextualized resource folders that give quick lesson sheets and games in active native scripts. Fully integrated with micro-planning and dynamic playbooks, allowing offline access in remote schools.",
                            Leaf
                        )
                        "community" -> Triple(
                            "👥 PEER COMMUNITY",
                            "Connecting the 9.5 Million teachers in India through hyper-localized school clusters. Share real solutions, vote on simple classroom strategies, and co-author regional teaching cookbooks.",
                            Coral
                        )
                        else -> Triple(
                            "📊 PLATFORM ARCHITECTURE",
                            "How Shikshak-Setu Works:\n\n• User query -> Local caching engine checks offline models.\n• Online query -> Routed through high-speed Google Gemini models for personalized responses.\n• Verification pipeline -> Validates classroom activities with immediate AI feedback and peer auditing.",
                            SlateDeep
                        )
                    }

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = info.first,
                            fontSize = 16.sp,
                            fontWeight = FontWeight.ExtraBold,
                            color = info.third,
                            letterSpacing = 1.sp
                        )
                        IconButton(onClick = { selectedFeatureDetail = null }) {
                            Icon(Icons.Default.Close, contentDescription = "Close", tint = SlateMuted)
                        }
                    }

                    Text(
                        text = info.second,
                        fontSize = 14.sp,
                        lineHeight = 20.sp,
                        color = SlateDeep,
                        modifier = Modifier.padding(vertical = 8.dp)
                    )

                    Button(
                        onClick = { selectedFeatureDetail = null },
                        colors = ButtonDefaults.buttonColors(containerColor = info.third),
                        shape = RoundedCornerShape(10.dp),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text("Okay, Got It", fontWeight = FontWeight.Bold, color = White)
                    }
                }
            }
        }
    }
}

@Composable
fun PillarCard(
    title: String,
    description: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    color: Color,
    bg: Color
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(20.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier.fillMaxWidth()
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.Top,
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .background(bg),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = color,
                    modifier = Modifier.size(24.dp)
                )
            }

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.ExtraBold,
                    color = SlateDeep,
                    modifier = Modifier.padding(bottom = 6.dp)
                )
                Text(
                    text = description,
                    fontSize = 12.5.sp,
                    lineHeight = 18.sp,
                    color = SlateMuted
                )
            }
        }
    }
}

@Composable
fun ExploreItemCard(
    title: String,
    desc: String,
    modifier: Modifier = Modifier
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(14.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = modifier.height(118.dp)
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = title,
                fontSize = 14.sp,
                fontWeight = FontWeight.Bold,
                color = SlateDeep
            )
            Text(
                text = desc,
                fontSize = 11.sp,
                lineHeight = 15.sp,
                color = SlateMuted
            )
        }
    }
}

@Composable
fun BulletPoint(text: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Box(
            modifier = Modifier
                .size(6.dp)
                .clip(RoundedCornerShape(50))
                .background(Amber)
        )
        Text(
            text = text,
            fontSize = 13.sp,
            color = SlateMid
        )
    }
}
