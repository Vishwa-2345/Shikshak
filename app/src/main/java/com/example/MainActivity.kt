package com.example

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.Localization
import com.example.ui.screens.*
import com.example.ui.theme.Cream
import com.example.ui.theme.MyApplicationTheme
import com.example.viewmodel.AppViewModel

class MainActivity : ComponentActivity() {
    private val viewModel: AppViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MyApplicationTheme {
                var currentScreen by remember { mutableStateOf("splash") }
                val onboardingCompleted by viewModel.isOnboardingCompleted.collectAsState()
                val teacher by viewModel.teacherState.collectAsState()
                val lang = teacher.language

                LaunchedEffect(onboardingCompleted) {
                    if (!onboardingCompleted && currentScreen != "splash" && currentScreen != "landing" && currentScreen != "signin" && currentScreen != "language" && currentScreen != "profile") {
                        currentScreen = "landing"
                    }
                }

                Scaffold(
                    modifier = Modifier.fillMaxSize(),
                    containerColor = Cream,
                    bottomBar = {
                        val isMainAppScreen = currentScreen in listOf("dashboard", "ask_ai", "cluster", "mirror", "progress", "settings")
                        if (isMainAppScreen && onboardingCompleted) {
                            BottomNavigationBar(
                                currentScreen = currentScreen,
                                lang = lang,
                                onScreenSelected = { currentScreen = it }
                            )
                        }
                    }
                ) { innerPadding ->
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(if (currentScreen in listOf("splash", "landing", "signin", "language", "profile")) PaddingValues(0.dp) else innerPadding)
                    ) {
                        when (currentScreen) {
                            "splash" -> SplashScreen(
                                onSplashFinished = {
                                    currentScreen = "landing"
                                }
                            )
                            "landing" -> LandingScreen(
                                viewModel = viewModel,
                                onNavigateToSignIn = { currentScreen = "signin" },
                                onNavigateToRegister = { currentScreen = "language" },
                                onNavigateToDashboard = { currentScreen = "dashboard" }
                            )
                            "signin" -> SignInScreen(
                                viewModel = viewModel,
                                onSignInSuccess = { currentScreen = "dashboard" },
                                onNavigateToRegister = { currentScreen = "language" },
                                onNavigateBack = { currentScreen = "landing" }
                            )
                            "language" -> LanguageSelectionScreen(
                                viewModel = viewModel,
                                onContinue = { currentScreen = "profile" }
                            )
                            "profile" -> ProfileSetupScreen(
                                viewModel = viewModel,
                                onComplete = { currentScreen = "dashboard" }
                            )
                            "dashboard" -> DashboardScreen(
                                viewModel = viewModel,
                                onNavigateToAsk = { currentScreen = "ask_ai" },
                                onNavigateToCluster = { currentScreen = "cluster" },
                                onNavigateToMirror = { currentScreen = "mirror" },
                                onNavigateToProgress = { currentScreen = "progress" }
                            )
                            "ask_ai" -> AskAIScreen(
                                viewModel = viewModel
                            )
                            "cluster" -> PeerClusterScreen(
                                viewModel = viewModel
                            )
                            "mirror" -> ClassroomMirrorScreen(
                                viewModel = viewModel
                            )
                            "progress" -> ProgressScreen(
                                viewModel = viewModel
                            )
                            "settings" -> SettingsScreen(
                                viewModel = viewModel
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun BottomNavigationBar(
    currentScreen: String,
    lang: String,
    onScreenSelected: (String) -> Unit
) {
    NavigationBar(
        tonalElevation = 8.dp,
        containerColor = Color.White,
        modifier = Modifier
            .clip(RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp))
            .testTag("app_bottom_nav_bar")
    ) {
        NavigationBarItem(
            selected = currentScreen == "dashboard",
            onClick = { onScreenSelected("dashboard") },
            icon = { Icon(if (currentScreen == "dashboard") Icons.Filled.Home else Icons.Outlined.Home, contentDescription = "Home") },
            label = { Text(Localization.translate("nav_home", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
        NavigationBarItem(
            selected = currentScreen == "ask_ai",
            onClick = { onScreenSelected("ask_ai") },
            icon = { Icon(if (currentScreen == "ask_ai") Icons.Filled.AutoAwesome else Icons.Outlined.AutoAwesome, contentDescription = "Ask AI") },
            label = { Text(Localization.translate("nav_ask_ai", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
        NavigationBarItem(
            selected = currentScreen == "cluster",
            onClick = { onScreenSelected("cluster") },
            icon = { Icon(if (currentScreen == "cluster") Icons.Filled.Group else Icons.Outlined.Group, contentDescription = "Cluster") },
            label = { Text(Localization.translate("nav_cluster", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
        NavigationBarItem(
            selected = currentScreen == "mirror",
            onClick = { onScreenSelected("mirror") },
            icon = { Icon(if (currentScreen == "mirror") Icons.Filled.CameraEnhance else Icons.Outlined.CameraEnhance, contentDescription = "Mirror") },
            label = { Text(Localization.translate("nav_mirror", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
        NavigationBarItem(
            selected = currentScreen == "progress",
            onClick = { onScreenSelected("progress") },
            icon = { Icon(if (currentScreen == "progress") Icons.Filled.BarChart else Icons.Outlined.BarChart, contentDescription = "Progress") },
            label = { Text(Localization.translate("nav_progress", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
        NavigationBarItem(
            selected = currentScreen == "settings",
            onClick = { onScreenSelected("settings") },
            icon = { Icon(if (currentScreen == "settings") Icons.Filled.Settings else Icons.Outlined.Settings, contentDescription = "Settings") },
            label = { Text(Localization.translate("nav_settings", lang), fontSize = 11.sp, fontWeight = FontWeight.Bold) },
            colors = navigationItemColors()
        )
    }
}

@Composable
fun navigationItemColors() = NavigationBarItemDefaults.colors(
    selectedIconColor = com.example.ui.theme.Amber,
    selectedTextColor = com.example.ui.theme.Amber,
    indicatorColor = com.example.ui.theme.AmberTint,
    unselectedIconColor = com.example.ui.theme.SlateMid,
    unselectedTextColor = com.example.ui.theme.SlateMid
)
