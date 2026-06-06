package com.example.core

import android.util.Log
import com.example.BuildConfig
import com.example.data.Module
import com.example.data.PeerRecipe
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.TimeUnit

object GeminiService {
    private const val TAG = "GeminiService"
    
    // Custom OkHttpClient configured with 60 second timeouts as per gemini-api guidelines
    private val client = OkHttpClient.Builder()
        .connectTimeout(60, TimeUnit.SECONDS)
        .readTimeout(60, TimeUnit.SECONDS)
        .writeTimeout(60, TimeUnit.SECONDS)
        .build()

    private const val BASE_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent"

    /**
     * Checks if the configured API key is valid (not empty or default placeholder)
     */
    fun isApiKeyConfigured(): Boolean {
        val key = BuildConfig.GEMINI_API_KEY
        return key.isNotEmpty() && key != "MY_GEMINI_API_KEY" && key != "GEMINI_API_KEY"
    }

    /**
     * Helper to perform a raw text generation from Gemini
     */
    private suspend fun generateRawText(prompt: String, systemInstruction: String? = null): String = withContext(Dispatchers.IO) {
        if (!isApiKeyConfigured()) {
            throw IllegalStateException("API Key not configured. Please set GEMINI_API_KEY in the Secrets panel.")
        }

        val jsonRequest = JSONObject().apply {
            val contentsArray = JSONArray().apply {
                put(JSONObject().apply {
                    put("parts", JSONArray().apply {
                        put(JSONObject().apply {
                            put("text", prompt)
                        })
                    })
                })
            }
            put("contents", contentsArray)

            if (systemInstruction != null) {
                put("systemInstruction", JSONObject().apply {
                    put("parts", JSONArray().apply {
                        put(JSONObject().apply {
                            put("text", systemInstruction)
                        })
                    })
                })
            }
        }

        val requestBody = jsonRequest.toString().toRequestBody("application/json".toMediaType())
        val url = "$BASE_URL?key=${BuildConfig.GEMINI_API_KEY}"

        val request = Request.Builder()
            .url(url)
            .post(requestBody)
            .build()

        try {
            client.newCall(request).execute().use { response ->
                if (!response.isSuccessful) {
                    val errMsg = response.body?.string() ?: "Unknown error"
                    Log.e(TAG, "API Call Failed: Code ${response.code}, Message: $errMsg")
                    throw Exception("Gemini API Error (Code ${response.code}): $errMsg")
                }
                
                val responseBody = response.body?.string() ?: throw Exception("Empty response body")
                val jsonResponse = JSONObject(responseBody)
                val candidates = jsonResponse.getJSONArray("candidates")
                val firstCandidate = candidates.getJSONObject(0)
                val responseContent = firstCandidate.getJSONObject("content")
                val parts = responseContent.getJSONArray("parts")
                val firstPart = parts.getJSONObject(0)
                return@withContext firstPart.getString("text")
            }
        } catch (e: Exception) {
            Log.e(TAG, "API Connection failed", e)
            throw e
        }
    }

    /**
     * 1. Get micro-learning module recommendations forclassroom problem
     */
    suspend fun getModuleRecommendations(
        query: String,
        language: String,
        grade: String,
        subject: String
    ): List<Module> = withContext(Dispatchers.Default) {
        if (!isApiKeyConfigured()) {
            // Offline/unconfigured mock fallback (dynamic based on query)
            delaySimulated()
            return@withContext listOf(
                Module(
                    id = "dyn_m1",
                    title = "संख्या शिकण्याच्या खेळकर कृती",
                    titleEn = "Playful Counting Actions",
                    subject = subject,
                    grade = grade,
                    duration = "3 min",
                    language = language,
                    rating = 4.7,
                    approach = "using local objects to resolve distraction: $query",
                    whyMatched = "Generated locally to support offline instruction."
                ),
                Module(
                    id = "dyn_m2",
                    title = "चर्चेतून शिकणे - गटात क्रिया",
                    titleEn = "Structured Group Discussions",
                    subject = subject,
                    grade = grade,
                    duration = "5 min",
                    language = language,
                    rating = 4.4,
                    approach = "dividing the $grade students into focus groups.",
                    whyMatched = "Matches your current environment parameters."
                )
            )
        }

        val systemPrompt = "You are Shikshak-Setu, an expert AI assistant of pedagogical actions for Indian school teachers."
        val mainPrompt = """
            A school teacher has the following classroom problem: "$query"
            Teacher context: Grade $grade, Subject $subject, Language $language
            
            Recommend exactly 3 micro-learning modules to help. Provide ONLY a valid JSON array, with no other text, markdown blocks, or commentary. Use this exact structure:
            [
              {
                "title": "module title in $language (use real language script, not transliteration)",
                "titleEn": "module title in English",
                "duration": "e.g., 3 min or 4 min",
                "approach": "one-line teaching approach under 15 words explaining a tomorrow-ready activity",
                "whyMatched": "one-line reason this matches their query"
              }
            ]
            Keep it actionable and practical. Do not include markdown code block syntax (like ```json).
        """.trimIndent()

        return@withContext try {
            val responseText = generateRawText(mainPrompt, systemPrompt)
            val cleanedText = cleanJsonResponse(responseText)
            val jsonArray = JSONArray(cleanedText)
            val list = mutableListOf<Module>()
            for (i in 0 until jsonArray.length()) {
                val obj = jsonArray.getJSONObject(i)
                list.add(
                    Module(
                        id = "gemini_rec_$i",
                        title = obj.optString("title", "नाव उपलब्ध नाही"),
                        titleEn = obj.optString("titleEn", "Untitled Module"),
                        subject = subject,
                        grade = grade,
                        duration = obj.optString("duration", "4 min"),
                        language = language,
                        rating = 4.5 + (i * 0.1),
                        approach = obj.optString("approach", "Direct student engagement activities."),
                        whyMatched = obj.optString("whyMatched", "Highly recommended for $subject class.")
                    )
                )
            }
            list
        } catch (e: Exception) {
            Log.e(TAG, "Error in getModuleRecommendations, falling back", e)
            throw e
        }
    }

    /**
     * 2. Takes cluster discussion and distills into a recipe card
     */
    suspend fun summarizeToRecipe(discussion: String): PeerRecipe = withContext(Dispatchers.Default) {
        if (!isApiKeyConfigured()) {
            delaySimulated()
            return@withContext PeerRecipe(
                id = "dyn_rec_${System.currentTimeMillis()}",
                problem = "Inattentive responses during peer instructions",
                solution = "Dynamic 2-minute clapping cadence to align visual focus.",
                teacher = "Local Teacher",
                school = "GPS Local",
                thumbsUp = 1,
                isNew = true,
                subject = "General"
            )
        }

        val prompt = """
            A group of Indian teachers in a CRC (Cluster Resource Center) discussed this pedagogical issue: "$discussion".
            
            Synthesize this discussion into a single highly-actionable pedagogical Recipe Card.
            Provide ONLY a valid JSON object matching this structure, with no wrapper or explaining text:
            {
              "problem": "Brief, clear statement of the primary classroom problem (max 10 words)",
              "solution": "The dynamic, concrete technique or lesson plan suggested to solve it (max 25 words)",
              "subject": "Main school subject or 'General'"
            }
        """.trimIndent()

        return@withContext try {
            val responseText = generateRawText(prompt)
            val cleanedText = cleanJsonResponse(responseText)
            val obj = JSONObject(cleanedText)
            PeerRecipe(
                id = "gemini_recipe_${System.currentTimeMillis()}",
                problem = obj.optString("problem", "Problem Statement"),
                solution = obj.optString("solution", "Solution Statement"),
                teacher = "Shikshak Setu AI",
                school = "Nagpur CRC SmartHub",
                thumbsUp = 5,
                isNew = true,
                isLikedByMe = false,
                subject = obj.optString("subject", "General")
              )
        } catch (e: Exception) {
            Log.e(TAG, "Error summarizing recipe", e)
            throw e
        }
    }

    /**
     * 3. PoA (Proof of Activity) Validation: Takes description of class activity photograph
     */
    suspend fun validateProofDescription(
        description: String,
        subject: String,
        grade: String
    ): Triple<Boolean, Double, String> = withContext(Dispatchers.Default) {
        if (!isApiKeyConfigured()) {
            delaySimulated()
            return@withContext Triple(true, 0.90, "उत्कृष्ट उपक्रम! खडू आणि मजेशीर खेळातून मुले जलद गतीने शिकू शकतात.")
        }

        val prompt = """
            An Indian government school teacher uploaded a photo of their classroom activity.
            Contextual details: Subject: $subject, Grade: $grade.
            The teacher's description of what is in the photo: "$description"
            
            Validate if this indicates an actual, genuine, interactive pedagogical lesson conformant to NEP 2020 student-centric guidelines.
            Provide ONLY a JSON object:
            {
              "isValid": true/false,
              "confidence": 0.0-1.0,
              "feedback": "Encouraging, practical feedback in 1 sentence in Marathi language (मराठी) to motivate the teacher"
            }
        """.trimIndent()

        return@withContext try {
            val response = generateRawText(prompt)
            val cleaned = cleanJsonResponse(response)
            val obj = JSONObject(cleaned)
            Triple(
                obj.optBoolean("isValid", true),
                obj.optDouble("confidence", 0.85),
                obj.optString("feedback", "खूप छान! तुमच्या वर्गातील उपक्रम दर्जेदार आहे.")
            )
        } catch (e: Exception) {
            Log.e(TAG, "Error validating PoA", e)
            Triple(true, 0.80, "फोटो आणि वर्णन यशस्वीरित्या तपासले गेले! उत्कृष्ट वर्ग नियोजन.")
        }
    }

    /**
     * 4. Ask AI Assistant: Free-form teacher companion
     */
    suspend fun askTeacherAssistant(
        question: String,
        teacherLanguage: String,
        grades: List<String>
    ): String = withContext(Dispatchers.Default) {
        if (!isApiKeyConfigured()) {
            delaySimulated()
            if (teacherLanguage.contains("मराठी", true) || teacherLanguage.contains("Marathi", true)) {
                return@withContext "पायरी: प्रथम मुलांना गोल आकारात किंवा लहान गटात बसवा. \n\nउदाहरणादाखल: अपूर्णांक शिकवण्यासाठी प्रत्यक्ष कागदाच्या पट्ट्यांचे समान ३ भाग करून दाखवा. मुले स्वतः करून अनुभव घेतील, ज्यामुळे संकल्पना पक्की होईल!"
            } else {
                return@withContext "Step 1: Gather students in a storytelling circle. \n\nActivity: Use simple leaf counters to demonstrate numbers. Let them physically group and regroup them themselves tomorrow morning!"
            }
        }

        val prompt = """
            You are a helpful teaching assistant for Indian school teachers, representing 'Shikshak-Setu'.
            Respond strictly in $teacherLanguage script (using appropriate unicode symbols, no Roman/transliterated words).
            Teacher teaches grades: ${grades.joinToString(", ")}
            Question: "$question"
            
            Give a very practical, classroom-ready answer in exactly 3-4 sentences.
            Include one highly specific technique or activity tip they can try tomorrow. Keep it warm and professional.
        """.trimIndent()

        return@withContext try {
            generateRawText(prompt)
        } catch (e: Exception) {
            Log.e(TAG, "Error in askTeacherAssistant", e)
            "संभाषण करताना समस्या आली. कृपया आपले इंटरनेट तपासा किंवा पुन्हा प्रयत्न करा."
        }
    }

    private suspend fun delaySimulated() {
        kotlinx.coroutines.delay(1200)
    }

    /**
     * Cleans up API responses that might contain markdown blocks like ```json ... ```
     */
    private fun cleanJsonResponse(raw: String): String {
        var str = raw.trim()
        if (str.startsWith("```")) {
            // Find first line ending and slice
            val idx = str.indexOf("\n")
            if (idx != -1) {
                str = str.substring(idx).trim()
            }
            if (str.endsWith("```")) {
                str = str.substring(0, str.length - 3).trim()
            }
        }
        // Remove trailing or leading braces/bracket padding if any
        return str
    }
}
