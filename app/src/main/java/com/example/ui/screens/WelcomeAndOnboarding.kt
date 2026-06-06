package com.example.ui.screens

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.School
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
import com.example.core.Localization
import com.example.data.MockData
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel
import kotlinx.coroutines.delay

@Composable
fun SplashScreen(
    onSplashFinished: () -> Unit
) {
    var startAnimation by remember { mutableStateOf(false) }
    
    val alphaAnim by animateFloatAsState(
        targetValue = if (startAnimation) 1f else 0f,
        animationSpec = twinSpring(800),
        label = "alpha"
    )
    
    val slideAnim by animateFloatAsState(
        targetValue = if (startAnimation) 0f else 60f,
        animationSpec = twinSpring(1000),
        label = "slide"
    )

    LaunchedEffect(key1 = true) {
        startAnimation = true
        delay(2500)
        onSplashFinished()
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .padding(24.dp),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            modifier = Modifier.offset(y = slideAnim.dp)
        ) {
            Canvas(
                modifier = Modifier
                    .size(120.dp)
                    .padding(8.dp)
            ) {
                val path = Path().apply {
                    moveTo(size.width * 0.1f, size.height * 0.8f)
                    quadraticTo(
                        size.width * 0.5f, size.height * 0.2f,
                        size.width * 0.9f, size.height * 0.8f
                    )
                    moveTo(size.width * 0.05f, size.height * 0.75f)
                    lineTo(size.width * 0.95f, size.height * 0.75f)
                }

                drawLine(
                    color = Amber,
                    start = Offset(size.width * 0.25f, size.height * 0.5f),
                    end = Offset(size.width * 0.25f, size.height * 0.75f),
                    strokeWidth = 6f
                )
                drawLine(
                    color = Amber,
                    start = Offset(size.width * 0.75f, size.height * 0.5f),
                    end = Offset(size.width * 0.75f, size.height * 0.75f),
                    strokeWidth = 6f
                )
                
                drawPath(
                    path = path,
                    color = Amber,
                    style = Stroke(width = 8f, cap = androidx.compose.ui.graphics.StrokeCap.Round)
                )

                drawCircle(
                    color = AmberLight.copy(alpha = 0.3f),
                    radius = 40f,
                    center = Offset(size.width * 0.5f, size.height * 0.35f)
                )
            }

            Spacer(modifier = Modifier.height(24.dp))

            Text(
                text = "शिक्षक सेतु",
                fontSize = 40.sp,
                fontWeight = FontWeight.ExtraBold,
                color = SlateDeep,
                fontFamily = FontFamily.SansSerif,
                textAlign = TextAlign.Center,
                modifier = Modifier.testTag("splash_title")
            )
            
            Text(
                text = "Shikshak-Setu",
                fontSize = 20.sp,
                fontWeight = FontWeight.Bold,
                color = Amber,
                fontFamily = FontFamily.SansSerif,
                textAlign = TextAlign.Center,
                letterSpacing = 1.sp
            )

            Spacer(modifier = Modifier.height(16.dp))

            Text(
                text = "रोज शिका. कक्षेत वापरा.",
                fontSize = 16.sp,
                fontWeight = FontWeight.Medium,
                color = SlateMuted,
                fontFamily = FontFamily.SansSerif,
                textAlign = TextAlign.Center
            )
        }
    }
}

@Composable
fun LanguageSelectionScreen(
    viewModel: AppViewModel,
    onContinue: () -> Unit
) {
    val selectedLangScript by viewModel.selectedLanguageScript.collectAsState()
    val selectedLangName by viewModel.selectedLanguageName.collectAsState()
    val list = MockData.languages
    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .verticalScroll(scrollState)
            .padding(24.dp)
    ) {
        Spacer(modifier = Modifier.height(30.dp))
        
        Text(
            text = "आपली भाषा निवडा",
            fontSize = 32.sp,
            fontWeight = FontWeight.Bold,
            color = SlateDeep,
            fontFamily = FontFamily.SansSerif
        )
        Text(
            text = "Choose Your Language",
            fontSize = 18.sp,
            fontWeight = FontWeight.Normal,
            color = SlateMuted,
            fontFamily = FontFamily.SansSerif,
            modifier = Modifier.padding(top = 4.dp, bottom = 24.dp)
        )

        val chunkedLangs = list.chunked(3)
        Column(
            verticalArrangement = Arrangement.spacedBy(12.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            chunkedLangs.forEach { rowItems ->
                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    rowItems.forEach { config ->
                        val isSelected = selectedLangScript == config.script
                        
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = if (isSelected) AmberTint else White,
                            border = BorderStroke(
                                width = if (isSelected) 2.5.dp else 1.dp,
                                color = if (isSelected) Amber else CreamDark
                            ),
                            modifier = Modifier
                                .weight(1f)
                                .aspectRatio(1f)
                                .clickable { viewModel.selectLanguage(config.script, config.name) }
                                .testTag("lang_card_${config.name}")
                        ) {
                            Box(modifier = Modifier.padding(8.dp)) {
                                if (isSelected) {
                                    Icon(
                                        imageVector = Icons.Default.CheckCircle,
                                        contentDescription = "Selected",
                                        tint = Amber,
                                        modifier = Modifier
                                            .size(16.dp)
                                            .align(Alignment.TopEnd)
                                    )
                                }
                                
                                Column(
                                    modifier = Modifier.fillMaxSize(),
                                    verticalArrangement = Arrangement.Center,
                                    horizontalAlignment = Alignment.CenterHorizontally
                                ) {
                                    Text(
                                        text = config.script,
                                        fontSize = 18.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = if (isSelected) Amber else SlateDeep,
                                        textAlign = TextAlign.Center
                                    )
                                    Spacer(modifier = Modifier.height(4.dp))
                                    Text(
                                        text = config.name,
                                        fontSize = 12.sp,
                                        color = SlateMuted,
                                        textAlign = TextAlign.Center
                                    )
                                }
                            }
                        }
                    }
                    if (rowItems.size < 3) {
                        repeat(3 - rowItems.size) {
                            Spacer(modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(30.dp))

        val buttonLabel = if (selectedLangScript.isEmpty()) {
            "Continue"
        } else {
            Localization.translate("lang_continue", selectedLangName)
        }

        Button(
            onClick = onContinue,
            enabled = selectedLangScript.isNotEmpty(),
            colors = ButtonDefaults.buttonColors(
                containerColor = Amber,
                contentColor = White,
                disabledContainerColor = CreamDark,
                disabledContentColor = SlateMuted
            ),
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .height(56.dp)
                .testTag("language_continue_button")
        ) {
            Text(
                text = buttonLabel,
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(modifier = Modifier.width(8.dp))
            Icon(Icons.Default.ChevronRight, contentDescription = null)
        }
    }
}

@Composable
fun ProfileSetupScreen(
    viewModel: AppViewModel,
    onComplete: () -> Unit
) {
    var name by remember { mutableStateOf("Meena Deshpande") }
    var school by remember { mutableStateOf("Zilla Parishad Primary School No. 14") }
    var district by remember { mutableStateOf("Nagpur") }
    var state by remember { mutableStateOf("Maharashtra") }

    val langName by viewModel.selectedLanguageName.collectAsState()
    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .padding(24.dp)
    ) {
        Spacer(modifier = Modifier.height(20.dp))

        Text(
            text = Localization.translate("profile_title", langName),
            fontSize = 30.sp,
            fontWeight = FontWeight.Bold,
            color = SlateDeep,
            fontFamily = FontFamily.SansSerif
        )
        Text(
            text = Localization.translate("profile_sub", langName),
            fontSize = 16.sp,
            color = SlateMuted,
            fontFamily = FontFamily.SansSerif,
            modifier = Modifier.padding(top = 4.dp, bottom = 24.dp)
        )

        Column(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .verticalScroll(scrollState),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Profile Input Fields with minimal clean styling
            OutlinedTextField(
                value = name,
                onValueChange = { name = it },
                label = { Text(Localization.translate("profile_name", langName)) },
                singleLine = true,
                shape = RoundedCornerShape(10.dp),
                colors = textFieldColors(),
                modifier = Modifier.fillMaxWidth().testTag("profile_name_input")
            )

            OutlinedTextField(
                value = school,
                onValueChange = { school = it },
                label = { Text(Localization.translate("profile_school", langName)) },
                singleLine = true,
                shape = RoundedCornerShape(10.dp),
                colors = textFieldColors(),
                leadingIcon = { Icon(Icons.Default.School, contentDescription = null, tint = Amber) },
                modifier = Modifier.fillMaxWidth()
            )

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                OutlinedTextField(
                    value = district,
                    onValueChange = { district = it },
                    label = { Text(Localization.translate("profile_district", langName)) },
                    singleLine = true,
                    shape = RoundedCornerShape(10.dp),
                    colors = textFieldColors(),
                    modifier = Modifier.weight(1f)
                )

                OutlinedTextField(
                    value = state,
                    onValueChange = { state = it },
                    label = { Text(Localization.translate("profile_state", langName)) },
                    singleLine = true,
                    shape = RoundedCornerShape(10.dp),
                    colors = textFieldColors(),
                    modifier = Modifier.weight(1f)
                )
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Info Card about the selected language
            Card(
                colors = CardDefaults.cardColors(containerColor = White),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Row(
                    modifier = Modifier
                        .padding(16.dp)
                        .fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(48.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(AmberTint),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "A",
                            fontSize = 20.sp,
                            fontWeight = FontWeight.Bold,
                            color = Amber
                        )
                    }
                    Spacer(modifier = Modifier.width(16.dp))
                    Column {
                        Text(
                            text = Localization.translate("profile_chosen_lang", langName),
                            fontSize = 11.sp,
                            color = SlateMuted,
                            fontWeight = FontWeight.Medium
                        )
                        Text(
                            text = if (langName.equals("English", ignoreCase = true)) "English" else "$langName (Regional)",
                            fontSize = 16.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep
                        )
                    }
                }
            }
            
            Spacer(modifier = Modifier.height(10.dp))
        }

        Button(
            onClick = {
                viewModel.completeProfile(name, school, district, state)
                onComplete()
            },
            enabled = name.isNotBlank() && school.isNotBlank(),
            colors = ButtonDefaults.buttonColors(
                containerColor = Amber,
                contentColor = White,
                disabledContainerColor = CreamDark,
                disabledContentColor = SlateMuted
            ),
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .height(56.dp)
                .testTag("profile_complete_button")
        ) {
            Text(
                text = Localization.translate("profile_complete_btn", langName),
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold,
                color = White
            )
            Spacer(modifier = Modifier.width(8.dp))
            Icon(Icons.Default.ChevronRight, contentDescription = null)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun textFieldColors() = OutlinedTextFieldDefaults.colors(
    focusedBorderColor = Amber,
    unfocusedBorderColor = CreamDark,
    focusedLabelColor = Amber,
    unfocusedLabelColor = SlateMuted,
    focusedContainerColor = White,
    unfocusedContainerColor = White,
    focusedTextColor = SlateDeep,
    unfocusedTextColor = SlateDeep
)

fun twinSpring(duration: Int): TweenSpec<Float> = tween(
    durationMillis = duration,
    easing = FastOutSlowInEasing
)
