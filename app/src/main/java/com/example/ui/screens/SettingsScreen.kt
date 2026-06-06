package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.GeminiService
import com.example.core.Localization
import com.example.data.MockData
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel

@Composable
fun SettingsScreen(
    viewModel: AppViewModel
) {
    val teacher by viewModel.teacherState.collectAsState()
    val isOffline by viewModel.isOfflineMode.collectAsState()
    val scrollState = rememberScrollState()
    val lang = teacher.language

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .verticalScroll(scrollState)
            .padding(horizontal = 24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Spacer(modifier = Modifier.height(10.dp))

        // Title
        Column {
            Text(
                text = Localization.translate("settings_title", lang),
                fontSize = 28.sp,
                fontWeight = FontWeight.Bold,
                color = SlateDeep,
                fontFamily = FontFamily.SansSerif
            )
            Text(
                text = Localization.translate("settings_sub", lang),
                fontSize = 15.sp,
                color = SlateMuted,
                fontFamily = FontFamily.SansSerif,
                modifier = Modifier.padding(top = 2.dp)
            )
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Profile Detail Static Card
        Card(
            colors = CardDefaults.cardColors(containerColor = White),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text(
                    text = Localization.translate("settings_teacher_id", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp
                )

                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(50.dp)
                            .clip(RoundedCornerShape(10.dp))
                            .background(AmberTint),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(Icons.Default.Person, contentDescription = null, tint = Amber)
                    }
                    Column {
                        Text(teacher.name.ifEmpty { "Default Teacher" }, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = SlateDeep)
                        Text(teacher.school.ifEmpty { Localization.translate("settings_unassigned", lang) }, fontSize = 12.sp, color = SlateMuted)
                    }
                }
            }
        }

        // Language Selection Card
        Card(
            colors = CardDefaults.cardColors(containerColor = White),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth().testTag("settings_language_card")
        ) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(AmberTint),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(Icons.Default.Language, contentDescription = null, tint = Amber)
                    }
                    Column {
                        Text(
                            text = Localization.translate("settings_language_title", lang),
                            fontSize = 14.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep
                        )
                        Text(
                            text = if (lang.equals("English", ignoreCase = true)) "Select preferred app display language" else "पसंतीची भाषा निवडा",
                            fontSize = 11.sp,
                            color = SlateMuted
                        )
                    }
                }

                // Row based responsive grid for Indian Languages
                val allLangs = MockData.languages
                val chunkedLangs = allLangs.chunked(3)
                
                Column(
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                    modifier = Modifier.fillMaxWidth().padding(top = 4.dp)
                ) {
                    chunkedLangs.forEach { rowItems ->
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            rowItems.forEach { config ->
                                val isSelected = lang.equals(config.name, ignoreCase = true)
                                Button(
                                    onClick = { viewModel.selectLanguage(config.script, config.name) },
                                    colors = ButtonDefaults.buttonColors(
                                        containerColor = if (isSelected) Amber else CreamDark,
                                        contentColor = if (isSelected) White else SlateDeep
                                    ),
                                    shape = RoundedCornerShape(10.dp),
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(44.dp)
                                        .testTag("lang_toggle_${config.name.lowercase()}"),
                                    contentPadding = PaddingValues(0.dp)
                                ) {
                                    Column(
                                        horizontalAlignment = Alignment.CenterHorizontally,
                                        verticalArrangement = Arrangement.Center
                                    ) {
                                        Text(config.script, fontWeight = FontWeight.Bold, fontSize = 11.sp, maxLines = 1)
                                        Text(config.name, fontSize = 9.sp, color = if (isSelected) White.copy(alpha = 0.8f) else SlateMuted, maxLines = 1)
                                    }
                                }
                            }
                            // Filler for empty spaces in the last row
                            if (rowItems.size < 3) {
                                repeat(3 - rowItems.size) {
                                    Spacer(modifier = Modifier.weight(1f))
                                }
                            }
                        }
                    }
                }
            }
        }

        // Offline state toggles
        Card(
            colors = CardDefaults.cardColors(containerColor = White),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth().testTag("settings_offline_card")
        ) {
            Row(
                modifier = Modifier
                    .padding(16.dp)
                    .fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    modifier = Modifier.weight(1f)
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(CoralTint),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(Icons.Default.CloudOff, contentDescription = null, tint = Coral)
                    }
                    Column {
                        Text(Localization.translate("settings_offline_title", lang), fontSize = 14.sp, fontWeight = FontWeight.Bold, color = SlateDeep)
                        Text(Localization.translate("settings_offline_desc", lang), fontSize = 11.sp, color = SlateMuted)
                    }
                }

                Switch(
                    checked = isOffline,
                    onCheckedChange = { viewModel.setOfflineMode(it) },
                    colors = SwitchDefaults.colors(
                        checkedThumbColor = White,
                        checkedTrackColor = Coral,
                        uncheckedThumbColor = SlateMuted,
                        uncheckedTrackColor = CreamDark
                    ),
                    modifier = Modifier.testTag("offline_switch")
                )
            }
        }

        // API Key Status Indicator info card
        Card(
            colors = CardDefaults.cardColors(containerColor = White),
            shape = RoundedCornerShape(20.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(
                    text = Localization.translate("settings_dev_status", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp
                )

                Row(
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(Localization.translate("settings_api_label", lang), fontSize = 14.sp, color = SlateDeep)
                    
                    Surface(
                        color = if (GeminiService.isApiKeyConfigured()) LeafTint else CoralTint,
                        shape = RoundedCornerShape(8.dp)
                    ) {
                        Text(
                            text = if (GeminiService.isApiKeyConfigured()) 
                                Localization.translate("settings_api_active", lang) 
                            else 
                                Localization.translate("settings_api_mock", lang),
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = if (GeminiService.isApiKeyConfigured()) Leaf else Coral,
                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
                        )
                    }
                }
                
                Text(
                    text = if (GeminiService.isApiKeyConfigured()) 
                        Localization.translate("settings_active_desc", lang) 
                    else 
                        Localization.translate("settings_mock_desc", lang),
                    fontSize = 11.sp,
                    color = SlateMuted,
                    lineHeight = 16.sp,
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(20.dp))

        // Reset Profile Button
        Button(
            onClick = { viewModel.resetProfile() },
            colors = ButtonDefaults.buttonColors(containerColor = Coral),
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
                .testTag("profile_reset_btn")
        ) {
            Icon(Icons.Default.Logout, contentDescription = null, tint = White)
            Spacer(modifier = Modifier.width(8.dp))
            Text(Localization.translate("settings_reset_btn", lang), fontWeight = FontWeight.Bold, color = White)
        }

        Spacer(modifier = Modifier.height(100.dp))
    }
}
