package com.example.ui.screens

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.GeminiService
import com.example.core.Localization
import com.example.data.PoASubmission
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Composable
fun ClassroomMirrorScreen(
    viewModel: AppViewModel
) {
    val submissions by viewModel.poaSubmissions.collectAsState()
    val activeSubmit by viewModel.activeSubmitStatus.collectAsState()
    val teacher by viewModel.teacherState.collectAsState()
    val lang = teacher.language
    
    val selectedSubject by viewModel.activePoaSubject.collectAsState()
    val selectedGrade by viewModel.activePoaGrade.collectAsState()
    val selectedImage by viewModel.activePoaImage.collectAsState()

    var isPhotoUploaded by remember { mutableStateOf(false) }
    var descriptionText by remember { mutableStateOf("") }
    
    var showSubjectDialog by remember { mutableStateOf(false) }
    var showGradeDialog by remember { mutableStateOf(false) }
    
    val scope = rememberCoroutineScope()

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(Cream)
            .statusBarsPadding()
            .padding(horizontal = 24.dp),
        contentPadding = PaddingValues(top = 16.dp, bottom = 120.dp)
    ) {
        // Title
        item {
            Column(modifier = Modifier.padding(vertical = 12.dp)) {
                Text(
                    text = "📸 " + Localization.translate("mirror_title", lang),
                    fontSize = 28.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep,
                    fontFamily = FontFamily.SansSerif
                )
                Text(
                    text = Localization.translate("mirror_sub", lang),
                    fontSize = 15.sp,
                    color = SlateMuted,
                    fontFamily = FontFamily.SansSerif,
                    modifier = Modifier.padding(top = 2.dp)
                )
            }
        }

        // Upload Area with responsive dashed border
        item {
            val hasFile = selectedImage != null || isPhotoUploaded
            
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(180.dp)
                    .drawBehind {
                        drawRoundRect(
                            color = if (hasFile) Leaf else Amber,
                            style = Stroke(
                                width = 4f,
                                pathEffect = PathEffect.dashPathEffect(floatArrayOf(15f, 12f), 0f)
                            ),
                            cornerRadius = CornerRadius(16.dp.toPx())
                        )
                    }
                    .background(
                        if (hasFile) LeafTint.copy(alpha = 0.5f) else AmberTint.copy(alpha = 0.2f),
                        shape = RoundedCornerShape(16.dp)
                    )
                    .clickable {
                        scope.launch {
                            viewModel.setPoaImage("classroom_magic_fraction_circles.png")
                            isPhotoUploaded = true
                        }
                    }
                    .padding(16.dp),
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) {
                    Icon(
                        imageVector = if (hasFile) Icons.Default.CheckCircle else Icons.Default.CameraEnhance,
                        contentDescription = "Upload Photo",
                        tint = if (hasFile) Leaf else Amber,
                        modifier = Modifier.size(48.dp)
                    )
                    
                    Spacer(modifier = Modifier.height(12.dp))
                    
                    Text(
                        text = if (hasFile) {
                            Localization.translate("mirror_photo_selected", lang)
                        } else {
                            Localization.translate("mirror_upload_prompt", lang)
                        },
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (hasFile) Leaf else SlateDeep
                    )
                    
                    Text(
                        text = if (hasFile) "classroom_capture_328.jpg" else Localization.translate("mirror_photo_desc", lang),
                        fontSize = 11.sp,
                        color = SlateMuted
                    )
                }
            }
        }

        // Input Form
        item {
            Spacer(modifier = Modifier.height(24.dp))
            Card(
                colors = CardDefaults.cardColors(containerColor = White),
                shape = RoundedCornerShape(20.dp),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                    Text(
                        text = Localization.translate("mirror_form_header", lang),
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = SlateMuted,
                        letterSpacing = 1.sp
                    )

                    // Subject Dropdowns
                    Column {
                        Text(
                            text = Localization.translate("mirror_form_subject", lang) + " *",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep
                        )
                        Spacer(modifier = Modifier.height(6.dp))
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            val defaultSubjects = listOf("Maths", "Hindi", "EVS")
                            defaultSubjects.forEach { sub ->
                                val selected = selectedSubject == sub
                                FilterChip(
                                    selected = selected,
                                    onClick = { viewModel.setPoaSubject(sub) },
                                    label = { Text(sub) },
                                    colors = FilterChipDefaults.filterChipColors(
                                        selectedContainerColor = AmberTint,
                                        selectedLabelColor = Amber
                                    )
                                )
                            }
                            
                            // Extra selected subject
                            if (selectedSubject.isNotEmpty() && selectedSubject !in defaultSubjects) {
                                FilterChip(
                                    selected = true,
                                    onClick = { },
                                    label = { Text(selectedSubject) },
                                    colors = FilterChipDefaults.filterChipColors(
                                        selectedContainerColor = AmberTint,
                                        selectedLabelColor = Amber
                                    )
                                )
                            }

                            // More subjects button
                            FilterChip(
                                selected = false,
                                onClick = { showSubjectDialog = true },
                                label = {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(16.dp), tint = SlateDeep)
                                        Spacer(modifier = Modifier.width(2.dp))
                                        Text("More...", fontSize = 12.sp, color = SlateDeep)
                                    }
                                },
                                colors = FilterChipDefaults.filterChipColors(
                                    containerColor = CreamDark
                                ),
                                modifier = Modifier.testTag("mirror_more_subjects")
                            )
                        }
                    }

                    Column {
                        Text(
                            text = Localization.translate("mirror_form_grade", lang) + " *",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep
                        )
                        Spacer(modifier = Modifier.height(6.dp))
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            val defaultGrades = listOf("Grade 2", "Grade 3", "Grade 5")
                            defaultGrades.forEach { grd ->
                                val selected = selectedGrade == grd
                                FilterChip(
                                    selected = selected,
                                    onClick = { viewModel.setPoaGrade(grd) },
                                    label = { Text(grd) },
                                    colors = FilterChipDefaults.filterChipColors(
                                        selectedContainerColor = AmberTint,
                                        selectedLabelColor = Amber
                                    )
                                )
                            }

                            // Extra selected grade
                            if (selectedGrade.isNotEmpty() && selectedGrade !in defaultGrades) {
                                FilterChip(
                                    selected = true,
                                    onClick = { },
                                    label = { Text(selectedGrade) },
                                    colors = FilterChipDefaults.filterChipColors(
                                        selectedContainerColor = AmberTint,
                                        selectedLabelColor = Amber
                                    )
                                )
                            }

                            // More grades button
                            FilterChip(
                                selected = false,
                                onClick = { showGradeDialog = true },
                                label = {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(16.dp), tint = SlateDeep)
                                        Spacer(modifier = Modifier.width(2.dp))
                                        Text("More...", fontSize = 12.sp, color = SlateDeep)
                                    }
                                },
                                colors = FilterChipDefaults.filterChipColors(
                                    containerColor = CreamDark
                                ),
                                modifier = Modifier.testTag("mirror_more_grades")
                            )
                        }
                    }

                    OutlinedTextField(
                        value = descriptionText,
                        onValueChange = { 
                            descriptionText = it
                            viewModel.setPoaDescription(it)
                        },
                        label = { Text(Localization.translate("mirror_form_description", lang)) },
                        placeholder = { Text(Localization.translate("mirror_form_desc_ph", lang)) },
                        shape = RoundedCornerShape(10.dp),
                        colors = textFieldColors(),
                        maxLines = 3,
                        modifier = Modifier.fillMaxWidth().testTag("poa_desc_input")
                    )

                    Button(
                        onClick = {
                            viewModel.submitPoA(descriptionText)
                            descriptionText = ""
                            isPhotoUploaded = false
                        },
                        enabled = (isPhotoUploaded || selectedImage != null) && descriptionText.isNotBlank(),
                        colors = ButtonDefaults.buttonColors(containerColor = Amber),
                        shape = RoundedCornerShape(12.dp),
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp)
                            .testTag("poa_submit_btn")
                    ) {
                        Text(
                            text = Localization.translate("mirror_form_submit_btn", lang),
                            fontWeight = FontWeight.Bold,
                            color = White
                        )
                    }
                }
            }
        }

        // Active Submission progress Stepper Status Panel
        if (activeSubmit != null) {
            item {
                Spacer(modifier = Modifier.height(24.dp))
                Text(
                    text = Localization.translate("mirror_form_verify_status", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp
                )
                Spacer(modifier = Modifier.height(12.dp))
                
                PoAStatusStepperWidget(activeSubmit!!, lang) {
                    viewModel.clearActiveSubmissionStatus()
                }
            }
        }

        // Previous Submissions Log Feed lists
        item {
            Spacer(modifier = Modifier.height(24.dp))
            Text(
                text = Localization.translate("mirror_form_history", lang),
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = SlateMuted,
                letterSpacing = 1.sp
            )
            Spacer(modifier = Modifier.height(12.dp))
        }

        items(submissions) { sub ->
            PoASubmissionLogCard(sub, lang)
        }
    }

    // Dialog for Subject Selection
    if (showSubjectDialog) {
        AlertDialog(
            onDismissRequest = { showSubjectDialog = false },
            title = { Text("Select Subject", color = SlateDeep, fontWeight = FontWeight.Bold) },
            text = {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(max = 300.dp)
                        .verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    val allSubjects = listOf(
                        "Maths", "Hindi", "EVS", "English", "Marathi", 
                        "Science", "Social Studies", "Sanskrit", 
                        "Art & Craft", "Physical Education", "Music", "Computer Science"
                    )
                    allSubjects.forEach { sub ->
                        val isSel = selectedSubject == sub
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    viewModel.setPoaSubject(sub)
                                    showSubjectDialog = false
                                }
                                .padding(vertical = 12.dp, horizontal = 8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(sub, fontSize = 16.sp, color = if (isSel) Amber else SlateDeep, fontWeight = if (isSel) FontWeight.Bold else FontWeight.Normal)
                            if (isSel) {
                                Icon(Icons.Default.Check, contentDescription = null, tint = Amber, modifier = Modifier.size(20.dp))
                            }
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showSubjectDialog = false }) {
                    Text("Close", color = Amber, fontWeight = FontWeight.Bold)
                }
            }
        )
    }

    // Dialog for Grade Selection
    if (showGradeDialog) {
        AlertDialog(
            onDismissRequest = { showGradeDialog = false },
            title = { Text("Select Class Grade", color = SlateDeep, fontWeight = FontWeight.Bold) },
            text = {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(max = 300.dp)
                        .verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    val allGrades = listOf(
                        "Grade 1", "Grade 2", "Grade 3", "Grade 4", "Grade 5", 
                        "Grade 6", "Grade 7", "Grade 8", "Grade 9", "Grade 10", 
                        "Grade 11", "Grade 12"
                    )
                    allGrades.forEach { grd ->
                        val isSel = selectedGrade == grd
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    viewModel.setPoaGrade(grd)
                                    showGradeDialog = false
                                }
                                .padding(vertical = 12.dp, horizontal = 8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(grd, fontSize = 16.sp, color = if (isSel) Amber else SlateDeep, fontWeight = if (isSel) FontWeight.Bold else FontWeight.Normal)
                            if (isSel) {
                                Icon(Icons.Default.Check, contentDescription = null, tint = Amber, modifier = Modifier.size(20.dp))
                            }
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showGradeDialog = false }) {
                    Text("Close", color = Amber, fontWeight = FontWeight.Bold)
                }
            }
        )
    }
}

@Composable
fun PoAStatusStepperWidget(
    submission: PoASubmission,
    lang: String,
    onDismiss: () -> Unit
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(20.dp),
        border = BorderStroke(1.dp, Amber.copy(alpha = 0.2f)),
        modifier = Modifier.fillMaxWidth()
    ) {
        Column(modifier = Modifier.padding(20.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = Localization.translate("mirror_form_verify_status", lang) + " " + submission.status,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep
                )
                
                if (submission.status == "Verified") {
                    IconButton(onClick = onDismiss) {
                        Icon(Icons.Default.Close, contentDescription = "Close", tint = SlateMuted)
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            listOf(
                StepperStage(
                    title = Localization.translate("mirror_form_stage_uploaded", lang),
                    desc = if (lang.equals("English", ignoreCase = true)) "Activity proof received successfully" else "पुराव्याची फाईल यशस्वीरीत्या मिळाली",
                    prog = 0.25f
                ),
                StepperStage(
                    title = Localization.translate("mirror_form_stage_ai", lang),
                    desc = if (lang.equals("English", ignoreCase = true)) "Gemini analyzing pedagogical markers" else "जेमिनी एआय द्वारे ऑडीट विश्लेषित होत आहे",
                    prog = 0.50f
                ),
                StepperStage(
                    title = Localization.translate("mirror_form_stage_peer", lang),
                    desc = if (lang.equals("English", ignoreCase = true)) "Pending final sync to CRC hub" else "समूह नकाशा समक्रमित प्रलंबित आहे",
                    prog = 0.75f
                ),
                StepperStage(
                    title = Localization.translate("mirror_form_stage_verified", lang),
                    desc = if (lang.equals("English", ignoreCase = true)) "3 CPD hours unlocked & recorded" else "३ तास अध्यापन सिपिडी क्रेडिट जमा झाले",
                    prog = 1.00f
                )
            ).forEachIndexed { index, stage ->
                val stageProgress = (index + 1) * 0.25f
                val isCompleted = submission.progressPercent >= stageProgress
                val isActive = submission.progressPercent == stageProgress - 0.25f

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.Top
                ) {
                    Column(
                        horizontalAlignment = Alignment.CenterHorizontally,
                        modifier = Modifier.width(36.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(24.dp)
                                .clip(CircleShape)
                                .background(
                                    if (isCompleted) Leaf else if (isActive) Amber else CreamDark
                                ),
                            contentAlignment = Alignment.Center
                        ) {
                            if (isCompleted) {
                                Icon(Icons.Default.Check, contentDescription = null, tint = White, modifier = Modifier.size(12.dp))
                            } else if (isActive) {
                                Box(
                                    modifier = Modifier
                                        .size(8.dp)
                                        .clip(CircleShape)
                                        .background(White)
                                )
                            }
                        }
                        
                        if (index < 3) {
                            Box(
                                modifier = Modifier
                                    .width(2.dp)
                                    .height(30.dp)
                                    .background(
                                        if (submission.progressPercent > stageProgress) Leaf else CreamDark
                                    )
                            )
                        }
                    }

                    Spacer(modifier = Modifier.width(12.dp))

                    Column {
                        Text(
                            text = stage.title,
                            fontSize = 14.sp,
                            fontWeight = if (isCompleted || isActive) FontWeight.Bold else FontWeight.Normal,
                            color = if (isCompleted || isActive) SlateDeep else SlateMuted
                        )
                        Text(
                            text = stage.desc,
                            fontSize = 11.sp,
                            color = SlateMuted
                        )
                    }
                }
            }

            if (submission.aiFeedback != null) {
                Spacer(modifier = Modifier.height(16.dp))
                Surface(
                    color = LeafTint,
                    shape = RoundedCornerShape(12.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(12.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(Icons.Default.AutoAwesome, contentDescription = null, tint = Leaf, modifier = Modifier.size(16.dp))
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = Localization.translate("mirror_form_gemini_feedback", lang),
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Bold,
                                color = Leaf
                            )
                        }
                        Spacer(modifier = Modifier.height(6.dp))
                        Text(
                            text = submission.aiFeedback ?: "",
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Medium,
                            color = SlateDeep
                        )
                        
                        if (submission.predictedBadge != null) {
                            Spacer(modifier = Modifier.height(6.dp))
                            Text(
                                text = Localization.translate("mirror_form_earned_badge", lang).replace("%s", submission.predictedBadge ?: ""),
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = Amber
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun PoASubmissionLogCard(sub: PoASubmission, lang: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(16.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 6.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    SubjectBadge(sub.subject)
                    GradeBadge(sub.grade)
                }
                
                Surface(
                    color = if (sub.status == "Verified") LeafTint else AmberTint,
                    shape = RoundedCornerShape(6.dp)
                ) {
                    Text(
                        text = if (sub.status == "Verified") {
                            Localization.translate("mirror_form_stage_verified", lang).replace(" ✓ Credit Earned!", "").trim()
                        } else {
                            Localization.translate("mirror_form_stage_ai", lang)
                        },
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (sub.status == "Verified") Leaf else Amber,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(10.dp))

            Text(
                text = sub.description,
                fontSize = 14.sp,
                color = SlateDeep,
                fontWeight = FontWeight.Medium
            )

            if (sub.aiFeedback != null) {
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = Localization.translate("mirror_form_ai_notes", lang) + ": " + sub.aiFeedback,
                    fontSize = 12.sp,
                    color = SlateMid,
                    fontWeight = FontWeight.Bold
                )
            }

            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = sub.timestamp,
                fontSize = 10.sp,
                color = SlateMuted
            )
        }
    }
}

data class StepperStage(
    val title: String,
    val desc: String,
    val prog: Float
)
