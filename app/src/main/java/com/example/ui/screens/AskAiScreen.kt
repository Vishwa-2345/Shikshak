package com.example.ui.screens

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.GeminiService
import com.example.core.Localization
import com.example.data.Module
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Composable
fun AskAIScreen(
    viewModel: AppViewModel
) {
    val query by viewModel.askAiQuery.collectAsState()
    val isLoading by viewModel.isAiLoading.collectAsState()
    val responseText by viewModel.aiResponseText.collectAsState()
    val recModules by viewModel.aiRecommendedModules.collectAsState()
    val recentQueries by viewModel.recentQueries.collectAsState()
    val isListening by viewModel.isListening.collectAsState()
    val isOffline by viewModel.isOfflineMode.collectAsState()
    val teacher by viewModel.teacherState.collectAsState()
    val lang = teacher.language

    val scope = rememberCoroutineScope()

    val infiniteTransition = rememberInfiniteTransition(label = "pulse")
    val pulseScale by infiniteTransition.animateFloat(
        initialValue = 1.0f,
        targetValue = if (isListening) 1.25f else 1.0f,
        animationSpec = infiniteRepeatable(
            animation = tween(800, easing = EaseInOutSine),
            repeatMode = RepeatMode.Reverse
        ),
        label = "mic_scale"
    )

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .padding(horizontal = 24.dp),
        contentPadding = PaddingValues(top = 16.dp, bottom = 90.dp)
    ) {
        // Title
        item {
            Column(modifier = Modifier.padding(vertical = 12.dp)) {
                Text(
                    text = Localization.translate("ask_ai_title", lang),
                    fontSize = 28.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep,
                    fontFamily = FontFamily.SansSerif
                )
                Text(
                    text = Localization.translate("ask_ai_sub", lang, teacher.languageScript),
                    fontSize = 15.sp,
                    color = SlateMuted,
                    fontFamily = FontFamily.SansSerif,
                    modifier = Modifier.padding(top = 2.dp)
                )
            }
        }

        // Voice Microphone Pulsing Block
        item {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 16.dp)
                    .background(White, shape = RoundedCornerShape(20.dp))
                    .padding(20.dp),
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(
                        text = if (isListening) {
                            Localization.translate("ask_ai_msg_listening", lang)
                        } else {
                            Localization.translate("ask_ai_press_speak", lang)
                        },
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (isListening) Amber else SlateDeep,
                        textAlign = TextAlign.Center
                    )
                    
                    Spacer(modifier = Modifier.height(16.dp))

                    Box(
                        contentAlignment = Alignment.Center,
                        modifier = Modifier
                            .scale(pulseScale)
                            .size(72.dp)
                            .clip(CircleShape)
                            .background(
                                Brush.radialGradient(
                                    colors = listOf(
                                        if (isListening) AmberLight else SlateMid.copy(alpha = 0.2f),
                                        if (isListening) Amber else SlateDeep
                                    )
                                )
                            )
                            .clickable {
                                if (isListening) {
                                    scope.launch {
                                        delay(300)
                                        // Simulate speaking in user's configured language
                                        val mockVoiceResult = if (lang.equals("English", ignoreCase = true)) {
                                            "Grade 3 pupils are getting confused on subtraction carry over digits, what hands-on method to help?"
                                        } else {
                                            "माझ्या इयत्ता ३ च्या वर्गातील मुले वजाबाकीचे चिन्ह विसरतात, काही सोपी कृती सांगा."
                                        }
                                        viewModel.stopListening(mockVoiceResult)
                                    }
                                } else {
                                    viewModel.startListening()
                                }
                            }
                    ) {
                        Icon(
                            imageVector = if (isListening) Icons.Default.Mic else Icons.Default.MicNone,
                            contentDescription = "Speak",
                            tint = White,
                            modifier = Modifier.size(32.dp)
                        )
                    }

                    if (isListening) {
                        Spacer(modifier = Modifier.height(12.dp))
                        Text(
                            text = "🔤 " + Localization.translate("ask_ai_recognizing", lang),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = Amber
                        )
                    }
                }
            }
        }

        // Query input Text box field with search button
        item {
            OutlinedTextField(
                value = query,
                onValueChange = { viewModel.updateAskAiQuery(it) },
                label = { Text(Localization.translate("ask_ai_text_place", lang).take(38) + "...") },
                placeholder = { Text(Localization.translate("ask_ai_text_place", lang)) },
                trailingIcon = {
                    IconButton(
                        onClick = { viewModel.submitAskAiQuery(query) },
                        enabled = query.isNotBlank() && !isLoading,
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(if (query.isNotBlank()) Amber else CreamDark)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Send,
                            contentDescription = "Submit",
                            tint = if (query.isNotBlank()) White else SlateMuted,
                            modifier = Modifier.size(18.dp)
                        )
                    }
                },
                shape = RoundedCornerShape(12.dp),
                colors = textFieldColors(),
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("ai_query_input")
            )
        }

        // Shimmer indicators when loading response
        if (isLoading) {
            item {
                Spacer(modifier = Modifier.height(20.dp))
                ShimmerSkeletonSection()
            }
        }

        // Conversation chatbot output response panel
        if (!isLoading && responseText != null) {
            item {
                Spacer(modifier = Modifier.height(20.dp))
                
                Card(
                    colors = CardDefaults.cardColors(containerColor = White),
                    shape = RoundedCornerShape(20.dp),
                    border = BorderStroke(1.dp, Amber.copy(alpha = 0.2f)),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("ai_response_box")
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Surface(
                                color = AmberTint,
                                shape = RoundedCornerShape(8.dp)
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.AutoAwesome,
                                        contentDescription = null,
                                        tint = Amber,
                                        modifier = Modifier.size(16.dp)
                                    )
                                    Spacer(modifier = Modifier.width(6.dp))
                                    Text(
                                        text = if (isOffline) {
                                            "✦ " + Localization.translate("settings_api_mock", lang)
                                        } else {
                                            "✦ " + Localization.translate("settings_api_active", lang)
                                        },
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = Amber
                                    )
                                }
                            }
                            
                            IconButton(onClick = { viewModel.clearAskAiResponse() }) {
                                Icon(Icons.Default.Close, contentDescription = "Clear", tint = SlateMuted)
                            }
                        }

                        Spacer(modifier = Modifier.height(16.dp))

                        // Render title header
                        Text(
                            text = Localization.translate("ask_ai_teaching_prescription", lang),
                            fontSize = 12.sp,
                            color = SlateMuted,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(bottom = 8.dp)
                        )

                        Text(
                            text = responseText ?: "",
                            fontSize = 16.sp,
                            lineHeight = 26.sp,
                            color = SlateDeep,
                            fontWeight = FontWeight.Normal,
                            fontFamily = FontFamily.SansSerif,
                            modifier = Modifier.testTag("ai_response_text")
                        )
                    }
                }
            }
        }

        // Module lists generated for the search
        if (!isLoading && recModules.isNotEmpty()) {
            item {
                Spacer(modifier = Modifier.height(24.dp))
                Text(
                    text = Localization.translate("ask_ai_recommended_reading", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp
                )
                Spacer(modifier = Modifier.height(12.dp))
            }

            items(recModules) { module ->
                ModuleRowCard(module = module, lang = lang) {
                    viewModel.completeModule(module.id)
                }
                Spacer(modifier = Modifier.height(12.dp))
            }
        }

        // Tap queries recommendations suggestion row
        if (!isLoading && responseText == null) {
            item {
                Spacer(modifier = Modifier.height(24.dp))
                Text(
                    text = Localization.translate("ask_ai_recent_queries", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp
                )
                Spacer(modifier = Modifier.height(12.dp))
                
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    recentQueries.forEach { querySuggestion ->
                        SuggestionQueryChip(querySuggestion) {
                            viewModel.submitAskAiQuery(querySuggestion)
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun ShimmerSkeletonSection() {
    Column(
        verticalArrangement = Arrangement.spacedBy(16.dp),
        modifier = Modifier.fillMaxWidth()
    ) {
        Card(
            colors = CardDefaults.cardColors(containerColor = White.copy(alpha = 0.6f)),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth(0.4f)
                        .height(20.dp)
                        .clip(RoundedCornerShape(4.dp))
                        .background(CreamDark)
                )
                Spacer(modifier = Modifier.height(12.dp))
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(14.dp)
                        .clip(RoundedCornerShape(4.dp))
                        .background(CreamDark)
                )
                Spacer(modifier = Modifier.height(8.dp))
                Box(
                    modifier = Modifier
                        .fillMaxWidth(0.85f)
                        .height(14.dp)
                        .clip(RoundedCornerShape(4.dp))
                        .background(CreamDark)
                )
                Spacer(modifier = Modifier.height(8.dp))
                Box(
                    modifier = Modifier
                        .fillMaxWidth(0.6f)
                        .height(14.dp)
                        .clip(RoundedCornerShape(4.dp))
                        .background(CreamDark)
                )
            }
        }
    }
}

@Composable
fun ModuleRowCard(module: Module, lang: String, onCompleted: () -> Unit) {
    var isDone by remember { mutableStateOf(module.isCompleted) }

    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(16.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier.fillMaxWidth()
    ) {
        Row(
            modifier = Modifier
                .padding(12.dp)
                .fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(60.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .background(
                        Brush.linearGradient(
                            colors = listOf(AmberLight, Amber)
                        )
                    ),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Default.PlayCircleOutline,
                    contentDescription = null,
                    tint = White,
                    modifier = Modifier.size(32.dp)
                )
            }

            Spacer(modifier = Modifier.width(16.dp))

            Column(
                modifier = Modifier.weight(1f)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        SubjectBadge(module.subject)
                        GradeBadge(module.grade)
                    }
                    Text(
                        text = "⏳ " + Localization.translate("dash_duration", lang, module.duration.replace(" mins", "").replace(" min", "").trim()),
                        fontSize = 11.sp,
                        color = SlateMuted,
                        fontWeight = FontWeight.Bold
                    )
                }
                
                Spacer(modifier = Modifier.height(6.dp))

                Text(
                    text = if (lang.equals("English", ignoreCase = true)) module.titleEn else module.title,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep
                )
                
                Text(
                    text = module.approach.ifEmpty { 
                        if (lang.equals("English", ignoreCase = true)) module.titleEn else module.title
                    },
                    fontSize = 12.sp,
                    color = SlateMuted,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis
                )

                if (module.whyMatched.isNotEmpty()) {
                    Text(
                        text = "✦ recommended",
                        fontSize = 11.sp,
                        color = Amber,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(top = 4.dp)
                    )
                }

                Spacer(modifier = Modifier.height(10.dp))

                if (isDone || module.isCompleted) {
                    Surface(
                        color = LeafTint,
                        shape = RoundedCornerShape(6.dp),
                        modifier = Modifier.align(Alignment.End)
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
                            isDone = true
                            onCompleted()
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = Amber),
                        shape = RoundedCornerShape(8.dp),
                        modifier = Modifier
                            .align(Alignment.End)
                            .height(32.dp),
                        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 0.dp)
                    ) {
                        Text(
                            text = if (lang.equals("English", ignoreCase = true)) "Play" else "सुरू करा",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = White
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun SuggestionQueryChip(
    text: String,
    onClick: () -> Unit
) {
    Surface(
        shape = RoundedCornerShape(12.dp),
        border = BorderStroke(1.dp, CreamDark),
        color = White,
        modifier = Modifier
            .clickable(onClick = onClick)
            .padding(vertical = 4.dp)
    ) {
        Text(
            text = text.take(18) + if (text.length > 18) "..." else "",
            fontSize = 12.sp,
            fontWeight = FontWeight.Medium,
            color = SlateDeep,
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp)
        )
    }
}
