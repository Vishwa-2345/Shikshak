package com.example.data

object MockData {
    val initialTeacher = Teacher(
        name = "Meena Deshpande",
        school = "Zilla Parishad Primary School No. 14",
        district = "Nagpur",
        state = "Maharashtra",
        language = "English",
        languageScript = "English",
        cpdCompleted = 28,
        cpdTarget = 50,
        cluster = "Nagpur CRC Cluster",
        clusterSize = 24,
        badgesEarned = 3
    )

    val defaultModules = listOf(
        Module(
            id = "m1",
            title = "संख्या समज - भाग समज करा",
            titleEn = "Understanding Fractions",
            subject = "Maths",
            grade = "Grade 5",
            duration = "3 min",
            language = "मराठी",
            rating = 4.5,
            approach = "चित्र रंगवून किंवा सोप्या पट्टी घड्या घालून प्रत्यक्ष भाग समजायला लावणे.",
            whyMatched = "Recommends visual separation patterns for conceptual understanding."
        ),
        Module(
            id = "m2",
            title = "दगड मोजणी - वजाबाकी",
            titleEn = "Stone Counting for Subtraction",
            subject = "Maths",
            grade = "Grade 3",
            duration = "4 min",
            language = "English",
            rating = 4.8,
            approach = "मैदानातील प्रत्यक्ष छोटे दगड आणि मणी वापरून वजाबाकीचा खेळ खेळणे.",
            whyMatched = "Provides a highly tactile method of subtracting quantities."
        ),
        Module(
            id = "m3",
            title = "स्वर-व्यंजन ओळख - ध्वनी खेळ",
            titleEn = "Phonics Sound Game",
            subject = "Hindi",
            grade = "Grade 2",
            duration = "2 min",
            language = "हिंदी",
            rating = 4.3,
            approach = "प्रत्येक वर्णासाठी टाळी किंवा शरीराचे हातवारे यांच्या साह्याने ध्वनी ओळखण्याची कृती.",
            whyMatched = "Engages students using active multisensory sound tracking."
        ),
        Module(
            id = "m4",
            title = "जल चक्र - खडू कृती",
            titleEn = "Water Cycle Chalk Activity",
            subject = "EVS",
            grade = "Grade 4",
            duration = "5 min",
            language = "English",
            rating = 4.6,
            approach = "मैदानावर खडूने मोठे चित्र काढून विद्यार्थ्यांना 'बाष्पीभवन' आणि 'पाऊस' खेळायला लावणे.",
            whyMatched = "Combines physical group play with physical sciences."
        )
    )

    val defaultRecipes = listOf(
        PeerRecipe(
            id = "pr1",
            problem = "Class 4 boys distracted during reading time",
            solution = "Paired reading with 2-min standing activity every 10 min.",
            teacher = "Suresh Kamble",
            school = "GPS Wardha",
            thumbsUp = 14,
            isNew = true,
            subject = "English"
        ),
        PeerRecipe(
            id = "pr2",
            problem = "Students confusing + and - signs",
            solution = "Red for minus, green for plus on blackboard for 3 weeks. Errors dropped 80%.",
            teacher = "Priya Nakade",
            school = "ZP School Amravati",
            thumbsUp = 9,
            isNew = false,
            subject = "Maths"
        ),
        PeerRecipe(
            id = "pr3",
            problem = "Low Monday morning attendance",
            solution = "5-minute storytelling circle every Monday. Attendance improved significantly.",
            teacher = "Anita Bhosale",
            school = "GPS Yavatmal No.3",
            thumbsUp = 22,
            isNew = false,
            subject = "Social Studies"
        )
    )

    val defaultBadges = listOf(
        Badge("b1", "🏅", "Phonics Champion", 5, true, "12 Dec 2025"),
        Badge("b2", "🔢", "Math Tactile", 10, true, "28 Feb 2026"),
        Badge("b3", "🤝", "Peer Contributor", 15, true, "15 Apr 2026"),
        Badge("b4", "📖", "Storyteller Pro", 5, false),
        Badge("b5", "🧪", "Lab Master", 20, false),
        Badge("b6", "👩‍🏫", "Mentor Pro", 25, false),
        Badge("b7", "🌳", "Eco-Educator", 30, false),
        Badge("b8", "🎭", "Drama in Class", 35, false),
        Badge("b9", "💻", "Digital Shikshak", 40, false),
        Badge("b10", "⚡", "Super Shikshak", 45, false),
        Badge("b11", "🏆", "NEP Explorer", 50, false),
        Badge("b12", "🌟", "FLN Guru", 60, false)
    )

    val monthlyCpdHours = mapOf(
        "Apr" to 2f,
        "May" to 3f,
        "Jun" to 4f,
        "Jul" to 5f,
        "Aug" to 6f,
        "Sep" to 4f,
        "Oct" to 4f
    )

    val languages = listOf(
        LanguageConfig("हिंदी", "Hindi"),
        LanguageConfig("मराठी", "Marathi"),
        LanguageConfig("தமிழ்", "Tamil"),
        LanguageConfig("తెలుగు", "Telugu"),
        LanguageConfig("ಕನ್ನಡ", "Kannada"),
        LanguageConfig("বাংলা", "Bengali"),
        LanguageConfig("पंजाबी", "Punjabi"),
        LanguageConfig("ગુજરાતી", "Gujarati"),
        LanguageConfig("English", "English")
    )
}

data class LanguageConfig(
    val script: String,
    val name: String
)
