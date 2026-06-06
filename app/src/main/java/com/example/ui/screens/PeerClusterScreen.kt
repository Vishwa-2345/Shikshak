package com.example.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.testTag
import com.example.data.Teacher
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.core.Localization
import com.example.data.PeerRecipe
import com.example.ui.theme.*
import com.example.viewmodel.AppViewModel
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PeerClusterScreen(
    viewModel: AppViewModel
) {
    val teacher by viewModel.teacherState.collectAsState()
    val recipes by viewModel.recipesList.collectAsState()
    val lang = teacher.language

    var showBottomSheet by remember { mutableStateOf(false) }

    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val scope = rememberCoroutineScope()

    Scaffold(
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = { showBottomSheet = true },
                containerColor = Amber,
                contentColor = White,
                icon = { Icon(Icons.Default.Add, contentDescription = null) },
                text = { Text(Localization.translate("cluster_share_fab", lang), fontWeight = FontWeight.Bold) },
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier
                    .padding(bottom = 80.dp)
                    .testTag("share_solution_fab")
            )
        },
        containerColor = Cream,
        modifier = Modifier.fillMaxSize()
    ) { innerPadding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(horizontal = 24.dp),
            contentPadding = PaddingValues(top = 16.dp, bottom = 120.dp)
        ) {
            // Header stats
            item {
                ClusterHeaderCard(teacher, lang)
            }

            // CustomPaint Connected Cluster illustration Widget
            item {
                Text(
                    text = Localization.translate("cluster_map_title", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp,
                    modifier = Modifier.padding(top = 16.dp)
                )
                
                Card(
                    colors = CardDefaults.cardColors(containerColor = White),
                    shape = RoundedCornerShape(20.dp),
                    elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 12.dp)
                ) {
                    Column(
                        modifier = Modifier.padding(16.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Text(
                            text = Localization.translate("cluster_connected_count", lang),
                            fontSize = 14.sp,
                            fontWeight = FontWeight.Bold,
                            color = SlateDeep,
                            textAlign = TextAlign.Center
                        )

                        Spacer(modifier = Modifier.height(12.dp))

                        ClusterDiagramWidget(
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(160.dp)
                        )
                    }
                }
            }

            // Shared Recipes Feed Section
            item {
                Text(
                    text = Localization.translate("cluster_recipes_feed", lang),
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateMuted,
                    letterSpacing = 1.sp,
                    modifier = Modifier.padding(vertical = 16.dp)
                )
            }

            items(recipes) { recipe ->
                PeerRecipeCard(recipe = recipe, lang = lang) {
                    viewModel.toggleThumbsUp(recipe.id)
                }
                Spacer(modifier = Modifier.height(16.dp))
            }
        }

        // Bottom sheet for recipe submission
        if (showBottomSheet) {
            ModalBottomSheet(
                onDismissRequest = { showBottomSheet = false },
                sheetState = sheetState,
                containerColor = Cream
            ) {
                ShareRecipeBottomSheetContent(
                    lang = lang,
                    onSubmit = { problem, solution, subject ->
                        viewModel.shareRecipe(problem, solution, subject)
                        scope.launch { sheetState.hide() }.invokeOnCompletion {
                            if (!sheetState.isVisible) {
                                showBottomSheet = false
                            }
                        }
                    },
                    onDismiss = {
                        scope.launch { sheetState.hide() }.invokeOnCompletion {
                            if (!sheetState.isVisible) {
                                showBottomSheet = false
                            }
                        }
                    }
                )
            }
        }
    }
}

@Composable
fun ClusterHeaderCard(teacher: Teacher, lang: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = SlateDeep),
        shape = RoundedCornerShape(24.dp),
        modifier = Modifier
            .fillMaxWidth()
            .testTag("cluster_header")
    ) {
        Column(modifier = Modifier.padding(20.dp)) {
            Text(
                text = teacher.cluster,
                fontSize = 22.sp,
                fontWeight = FontWeight.Bold,
                color = White
            )
            Text(
                text = "${teacher.district}, ${teacher.state}",
                fontSize = 14.sp,
                color = White.copy(alpha = 0.7f),
                modifier = Modifier.padding(top = 2.dp)
            )

            Spacer(modifier = Modifier.height(16.dp))

            // Stat columns row
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                val val1 = if (lang.equals("English", ignoreCase = true)) "Teachers" else "शिक्षक"
                val val2 = if (lang.equals("English", ignoreCase = true)) "Recipes Today" else "आजचे प्रयोग"
                val val3 = if (lang.equals("English", ignoreCase = true)) "Badges" else "बॅजेस"

                ClusterStatItem("${teacher.clusterSize} $val1", val1, Icons.Default.Group)
                ClusterStatItem("3 $val2", val2, Icons.Default.MenuBook)
                ClusterStatItem("12 $val3", val3, Icons.Default.EmojiEvents)
            }
        }
    }
}

@Composable
fun ClusterStatItem(title: String, desc: String, icon: androidx.compose.ui.graphics.vector.ImageVector) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Box(
            modifier = Modifier
                .size(32.dp)
                .clip(CircleShape)
                .background(White.copy(alpha = 0.15f)),
            contentAlignment = Alignment.Center
        ) {
            Icon(imageVector = icon, contentDescription = null, tint = Amber, modifier = Modifier.size(16.dp))
        }
        Column {
            Text(title, color = White, fontSize = 12.sp, fontWeight = FontWeight.Bold)
            Text(desc, color = White.copy(alpha = 0.6f), fontSize = 10.sp)
        }
    }
}

@Composable
fun ClusterDiagramWidget(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier) {
        val center = Offset(size.width / 2, size.height / 2)
        val outerRadius = size.height * 0.35f
        
        val surPoints = listOf(
            Offset(center.x - outerRadius, center.y - outerRadius * 0.7f),
            Offset(center.x + outerRadius, center.y - outerRadius * 0.7f),
            Offset(center.x - outerRadius * 0.8f, center.y + outerRadius),
            Offset(center.x + outerRadius * 0.8f, center.y + outerRadius)
        )

        val dashEffect = PathEffect.dashPathEffect(floatArrayOf(15f, 10f), 0f)
        
        surPoints.forEach { point ->
            drawLine(
                color = Amber.copy(alpha = 0.5f),
                start = center,
                end = point,
                strokeWidth = 4f,
                pathEffect = dashEffect
            )
        }

        surPoints.forEach { point ->
            drawCircle(
                color = White,
                radius = 45f,
                center = point,
                style = Stroke(width = 6f)
            )
            drawCircle(
                color = SlateMid,
                radius = 42f,
                center = point
            )
        }

        drawCircle(
            color = AmberLight,
            radius = 58f,
            center = center
        )
        drawCircle(
            color = Amber,
            radius = 50f,
            center = center
        )
    }
}

@Composable
fun PeerRecipeCard(
    recipe: PeerRecipe,
    lang: String,
    onThumbsUpClick: () -> Unit
) {
    Card(
        colors = CardDefaults.cardColors(containerColor = White),
        shape = RoundedCornerShape(20.dp),
        border = BorderStroke(1.dp, CreamDark),
        modifier = Modifier
            .fillMaxWidth()
            .testTag("recipe_card_${recipe.id}")
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            // Problem
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(CoralTint, shape = RoundedCornerShape(12.dp))
                    .padding(12.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(6.dp)
                            .clip(CircleShape)
                            .background(Coral)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "🔴 " + if (lang.equals("English", ignoreCase = true)) "THE PROBLEM" else "अडचण",
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = Coral,
                        letterSpacing = 0.5.sp
                    )
                }
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = recipe.problem,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep
                )
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Solution
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(LeafTint, shape = RoundedCornerShape(12.dp))
                    .padding(12.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(6.dp)
                            .clip(CircleShape)
                            .background(Leaf)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "✅ " + if (lang.equals("English", ignoreCase = true)) "PEER ACTION RECIPE" else "उपाय",
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = Leaf,
                        letterSpacing = 0.5.sp
                    )
                }
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = recipe.solution,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.Bold,
                    color = SlateDeep
                )
            }

            Divider(color = CreamDark, modifier = Modifier.padding(vertical = 12.dp))

            // Footer row
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(32.dp)
                            .clip(CircleShape)
                            .background(SlateMid),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = recipe.teacher.take(2).uppercase(),
                            fontSize = 12.sp,
                            color = White,
                            fontWeight = FontWeight.Bold
                        )
                    }
                    Column {
                        Text(recipe.teacher, fontSize = 13.sp, fontWeight = FontWeight.Bold, color = SlateDeep)
                        Text(recipe.school, fontSize = 11.sp, color = SlateMuted)
                    }
                }

                // Stateful Thumbs-up button
                IconButton(
                    onClick = onThumbsUpClick,
                    modifier = Modifier
                        .clip(RoundedCornerShape(8.dp))
                        .background(if (recipe.isLikedByMe) AmberTint else CreamDark.copy(alpha = 0.3f))
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(
                            imageVector = if (recipe.isLikedByMe) Icons.Default.ThumbUp else Icons.Default.ThumbUpOffAlt,
                            contentDescription = "Like",
                            tint = if (recipe.isLikedByMe) Amber else SlateDeep,
                            modifier = Modifier.size(16.dp)
                        )
                        Text(
                            text = recipe.thumbsUp.toString(),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = if (recipe.isLikedByMe) Amber else SlateDeep
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ShareRecipeBottomSheetContent(
    lang: String,
    onSubmit: (problem: String, solution: String, subject: String) -> Unit,
    onDismiss: () -> Unit
) {
    var problem by remember { mutableStateOf("") }
    var solution by remember { mutableStateOf("") }
    var subject by remember { mutableStateOf("Maths") }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text(
            text = Localization.translate("cluster_dialog_title", lang),
            fontSize = 24.sp,
            fontWeight = FontWeight.Bold,
            color = SlateDeep,
            fontFamily = FontFamily.SansSerif
        )
        Text(
            text = Localization.translate("cluster_dialog_sub", lang),
            fontSize = 13.sp,
            color = SlateMuted
        )

        OutlinedTextField(
            value = problem,
            onValueChange = { problem = it },
            label = { Text(Localization.translate("cluster_dialog_problem", lang)) },
            placeholder = { Text(Localization.translate("cluster_dialog_problem_ph", lang)) },
            shape = RoundedCornerShape(10.dp),
            colors = textFieldColors(),
            maxLines = 3,
            modifier = Modifier.fillMaxWidth().testTag("add_recipe_problem")
        )

        OutlinedTextField(
            value = solution,
            onValueChange = { solution = it },
            label = { Text(Localization.translate("cluster_dialog_solution", lang)) },
            placeholder = { Text(Localization.translate("cluster_dialog_solution_ph", lang)) },
            shape = RoundedCornerShape(10.dp),
            colors = textFieldColors(),
            maxLines = 4,
            modifier = Modifier.fillMaxWidth().testTag("add_recipe_solution")
        )

        // Dropdown selection
        Column {
            Text(Localization.translate("cluster_dialog_subject_lbl", lang), fontSize = 12.sp, fontWeight = FontWeight.Bold, color = SlateDeep)
            Spacer(modifier = Modifier.height(8.dp))
            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                listOf("Maths", "Hindi", "EVS").forEach { sub ->
                    val selected = subject == sub
                    FilterChip(
                        selected = selected,
                        onClick = { subject = sub },
                        label = { Text(sub) },
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = AmberTint,
                            selectedLabelColor = Amber
                        )
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            OutlinedButton(
                onClick = onDismiss,
                shape = RoundedCornerShape(12.dp),
                modifier = Modifier.weight(1f).height(50.dp)
            ) {
                Text(Localization.translate("cluster_dialog_cancel", lang), fontWeight = FontWeight.Bold, color = SlateDeep)
            }
            Button(
                onClick = { onSubmit(problem, solution, subject) },
                enabled = problem.isNotBlank() && solution.isNotBlank(),
                colors = ButtonDefaults.buttonColors(containerColor = Amber),
                shape = RoundedCornerShape(12.dp),
                modifier = Modifier.weight(1f).height(50.dp).testTag("add_recipe_submit_btn")
            ) {
                Text(Localization.translate("cluster_dialog_submit", lang), fontWeight = FontWeight.Bold, color = White)
            }
        }
    }
}
