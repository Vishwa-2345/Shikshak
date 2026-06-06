package com.example.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.Localization
import com.example.data.MockData
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel

@Composable
fun SignInScreen(
    viewModel: AppViewModel,
    onSignInSuccess: () -> Unit,
    onNavigateToRegister: () -> Unit,
    onNavigateBack: () -> Unit
) {
    val selectedLanguageName by viewModel.selectedLanguageName.collectAsState()
    val lang = selectedLanguageName.ifEmpty { "English" }

    var username by remember { mutableStateOf("") }
    var schoolCode by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var showPassword by remember { mutableStateOf(false) }
    var errorMessage by remember { mutableStateOf<String?>(null) }

    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .verticalScroll(scrollState)
            .padding(24.dp)
    ) {
        // Back Button
        IconButton(
            onClick = onNavigateBack,
            modifier = Modifier
                .align(Alignment.Start)
                .testTag("signin_back_btn")
        ) {
            Icon(Icons.Default.ArrowBack, contentDescription = "Back", tint = SlateDeep)
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Screen Heading
        Text(
            text = Localization.translate("signin_header", lang),
            fontSize = 30.sp,
            fontWeight = FontWeight.Bold,
            color = SlateDeep,
            fontFamily = FontFamily.SansSerif,
            modifier = Modifier.testTag("signin_title")
        )
        Text(
            text = Localization.translate("signin_sub", lang),
            fontSize = 14.sp,
            color = SlateMuted,
            fontFamily = FontFamily.SansSerif,
            modifier = Modifier.padding(top = 4.dp, bottom = 24.dp)
        )

        Column(
            modifier = Modifier.fillMaxWidth(),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Form Fields
            OutlinedTextField(
                value = username,
                onValueChange = { 
                    username = it
                    errorMessage = null
                },
                label = { Text(Localization.translate("signin_username_lbl", lang)) },
                placeholder = { Text(Localization.translate("signin_username_ph", lang)) },
                singleLine = true,
                shape = RoundedCornerShape(10.dp),
                colors = textFieldColors(),
                leadingIcon = { Icon(Icons.Default.Person, contentDescription = null, tint = Amber) },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("signin_username_input")
            )

            OutlinedTextField(
                value = schoolCode,
                onValueChange = { 
                    schoolCode = it
                    errorMessage = null
                },
                label = { Text(Localization.translate("signin_school_code_lbl", lang)) },
                placeholder = { Text(Localization.translate("signin_school_code_ph", lang)) },
                singleLine = true,
                shape = RoundedCornerShape(10.dp),
                colors = textFieldColors(),
                leadingIcon = { Icon(Icons.Default.School, contentDescription = null, tint = Amber) },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("signin_school_code_input")
            )

            OutlinedTextField(
                value = password,
                onValueChange = { 
                    password = it
                    errorMessage = null
                },
                label = { Text(Localization.translate("signin_password_lbl", lang)) },
                singleLine = true,
                shape = RoundedCornerShape(10.dp),
                colors = textFieldColors(),
                leadingIcon = { Icon(Icons.Default.Lock, contentDescription = null, tint = Amber) },
                trailingIcon = {
                    val icon = if (showPassword) Icons.Default.Visibility else Icons.Default.VisibilityOff
                    IconButton(onClick = { showPassword = !showPassword }) {
                        Icon(icon, contentDescription = "Toggle password visibility", tint = SlateMuted)
                    }
                },
                visualTransformation = if (showPassword) VisualTransformation.None else PasswordVisualTransformation(),
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("signin_password_input")
            )

            if (errorMessage != null) {
                Text(
                    text = errorMessage!!,
                    color = Coral,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.fillMaxWidth(),
                    textAlign = TextAlign.Start
                )
            }

            Spacer(modifier = Modifier.height(8.dp))

            // Quick DEMO login setup
            Text(
                text = Localization.translate("signin_quick_demo", lang),
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                letterSpacing = 1.sp
            )

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                // Profile Card 1
                DemoProfileCard(
                    name = "Meena Deshpande",
                    school = "ZP Primary Nagpur",
                    isActive = username == "Meena Deshpande",
                    onClick = {
                        username = "Meena Deshpande"
                        schoolCode = "27240815102"
                        password = "password123"
                        errorMessage = null
                        viewModel.selectLanguage("English", "English")
                    },
                    modifier = Modifier.weight(1f)
                )

                // Profile Card 2
                DemoProfileCard(
                    name = "Suresh Kamble",
                    school = "GPS Wardha",
                    isActive = username == "Suresh Kamble",
                    onClick = {
                        username = "Suresh Kamble"
                        schoolCode = "27240911004"
                        password = "password123"
                        errorMessage = null
                        viewModel.selectLanguage("English", "English")
                    },
                    modifier = Modifier.weight(1f)
                )
            }
        }

        Spacer(modifier = Modifier.height(30.dp))

        // Action Buttons
        Column(
            modifier = Modifier.fillMaxWidth(),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Button(
                onClick = {
                    if (username.isBlank() || schoolCode.isBlank() || password.isBlank()) {
                        errorMessage = Localization.translate("signin_err_fields", lang)
                    } else {
                        // Successfully Log in user!
                        // If it's Meena, use initialTeacher info. If it's Suresh, update appropriately.
                        if (username == "Suresh Kamble") {
                            viewModel.completeProfile(
                                name = "Suresh Kamble",
                                school = "GPS Wardha School",
                                district = "Wardha",
                                state = "Maharashtra"
                            )
                        } else {
                            viewModel.completeProfile(
                                name = username,
                                school = if (schoolCode == "27240815102") "Zilla Parishad Primary School No. 14" else "Government Primary School",
                                district = "Nagpur",
                                state = "Maharashtra"
                            )
                        }
                        onSignInSuccess()
                    }
                },
                colors = ButtonDefaults.buttonColors(containerColor = Amber),
                shape = RoundedCornerShape(12.dp),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp)
                    .testTag("signin_submit_btn")
            ) {
                Text(
                    text = Localization.translate("signin_submit", lang),
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold,
                    color = White
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth().padding(bottom = 20.dp),
                horizontalArrangement = Arrangement.Center,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(Localization.translate("signin_new_here", lang) + " ", fontSize = 13.sp, color = SlateMuted)
                Text(
                    text = Localization.translate("signin_register_link", lang),
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Bold,
                    color = Amber,
                    modifier = Modifier
                        .clickable { onNavigateToRegister() }
                        .testTag("goto_register_btn")
                )
            }
        }
    }
}

@Composable
fun DemoProfileCard(
    name: String,
    school: String,
    isActive: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        shape = RoundedCornerShape(12.dp),
        color = if (isActive) AmberTint else White,
        border = BorderStroke(
            width = if (isActive) 2.dp else 1.dp,
            color = if (isActive) Amber else CreamDark
        ),
        modifier = modifier
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(24.dp)
                        .clip(RoundedCornerShape(6.dp))
                        .background(if (isActive) Amber else AmberTint),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Person,
                        contentDescription = null,
                        tint = if (isActive) White else Amber,
                        modifier = Modifier.size(14.dp)
                    )
                }
                Text(
                    text = name,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep,
                    maxLines = 1
                )
            }
            Text(
                text = school,
                fontSize = 11.sp,
                color = SlateMuted,
                maxLines = 1
            )
        }
    }
}
