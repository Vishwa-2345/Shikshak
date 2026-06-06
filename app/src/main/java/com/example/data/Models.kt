package com.example.data

data class Teacher(
    val name: String,
    val school: String,
    val district: String,
    val state: String,
    val language: String,
    val languageScript: String,
    val cpdCompleted: Int,
    val cpdTarget: Int,
    val cluster: String,
    val clusterSize: Int,
    val badgesEarned: Int
)

data class Module(
    val id: String,
    val title: String,
    val titleEn: String,
    val subject: String,
    val grade: String,
    val duration: String,
    val language: String,
    val rating: Double,
    val approach: String = "",
    val whyMatched: String = "",
    val isCompleted: Boolean = false
)

data class PeerRecipe(
    val id: String,
    val problem: String,
    val solution: String,
    val teacher: String,
    val school: String,
    val thumbsUp: Int,
    val isNew: Boolean,
    val isLikedByMe: Boolean = false,
    val subject: String = "General"
)

data class Badge(
    val id: String,
    val emoji: String,
    val title: String,
    val cpdRequirement: Int,
    val isEarned: Boolean,
    val earnedDate: String? = null
)

data class PoASubmission(
    val id: String,
    val subject: String,
    val grade: String,
    val description: String,
    val imagePath: String? = null,
    val status: String, // "Uploaded" | "AI checking" | "Peer Review" | "Verified"
    val timestamp: String,
    val aiFeedback: String? = null,
    val predictedBadge: String? = null,
    val progressPercent: Float = 0.25f // Stage progress: 0.25, 0.50, 0.75, 1.00
)
