class Localization {
  static const _translations = <String, Map<String, String>>{
    'English': {
      'nav_home': 'Home',
      'nav_ask_ai': 'Ask AI',
      'nav_cluster': 'Cluster',
      'nav_mirror': 'Mirror',
      'nav_progress': 'Progress',
      'nav_settings': 'Settings',
      'dash_greetings': 'Hello, %s 👋',
      'dash_notifications': 'Notifications',
      'dash_offline_warning':
          'Offline Mode Active! Simulating locally to preserve full features.',
      'dash_cpd_target': 'CPD Target Status',
      'dash_hours_completed': 'Hours Completed',
      'dash_unlocked_badges': 'Unlocked Badges',
      'dash_todays_challenge': "TODAY'S EDUCATION CHALLENGE",
      'dash_complete_module_btn': 'Complete Module & Earn 1 CPD Hour',
      'dash_module_completed': 'Completed ✓',
      'dash_quick_actions': 'QUICK ACTIONS',
      'dash_action_ask': 'Ask AI Helper',
      'dash_action_cluster': 'Peer Cluster',
      'dash_action_mirror': 'Class Mirror',
      'dash_action_progress': 'My Progress',
      'dash_recent_modules': 'RECENT DEPT MICRO-MODULES',
      'dash_duration': '%s min',
      'dash_diksha_sync': 'DIKSHA DIRECT SYNC',
      'dash_diksha_desc':
          'Automatically sync profile credits to the Ministry of Education DIKSHA portal.',
      'ask_ai_title': "Today's teaching puzzle?",
      'ask_ai_sub':
          'Ask in %s / Hindi / English for immediate pedagogical help',
      'ask_ai_press_speak': 'Press to Speak',
      'ask_ai_msg_listening': 'Listening... Speak your problem',
      'ask_ai_recognizing': 'Recognizing language...',
      'ask_ai_text_place':
          'Describe what concept or topic your students are struggling with...',
      'ask_ai_submit_btn': 'Ask Gemini',
      'ask_ai_recent_queries': 'RECENT PEDAGOGICAL SEARCHES',
      'ask_ai_teaching_prescription': 'GEMINI TEACHING PRESCRIPTION',
      'ask_ai_recommended_reading': 'RECOMMENDED TRAINING MATERIALS',
      'ask_ai_offline_error':
          'Offline Mode is Active. To query Gemini Assistant, please disable offline mode in settings.',
      'cluster_header_desc':
          'You are registered in standard %s under the Block Research Centre.',
      'cluster_joined': '%s Teachers Joined',
      'cluster_map_title': 'MY CRC SECTOR MAP',
      'cluster_connected_count':
          'Your learning micro-hub: 24 active teachers connected',
      'cluster_recipes_feed': 'PEER RECIPES FEED',
      'cluster_share_fab': 'Share Recipe',
      'cluster_dialog_title': 'Share Your Success Recipe',
      'cluster_dialog_sub':
          'Your pedagogical prescription will be distilled and synced to the cluster map.',
      'cluster_dialog_problem': 'What was the classroom problem?',
      'cluster_dialog_problem_ph':
          'e.g., Grade 4 students confused on subtraction signs...',
      'cluster_dialog_solution': 'What was your recipe solution?',
      'cluster_dialog_solution_ph':
          'e.g., Used green counters for plus and red for minus...',
      'cluster_dialog_subject_lbl': 'Select Subject:',
      'cluster_dialog_cancel': 'Cancel',
      'cluster_dialog_submit': 'Submit',
      'mirror_title': 'Classroom Mirror',
      'mirror_sub':
          'Upload actual classroom proof of application (PoA) to earn verified credits',
      'mirror_upload_prompt': 'Upload Activity Photo',
      'mirror_photo_selected': 'Photo successfully selected! ✓',
      'mirror_photo_desc': 'Take photo or upload image file (Max 5MB)',
      'mirror_form_header': 'SUBMISSION DETAILS',
      'mirror_form_subject': 'Syllabus Subject',
      'mirror_form_grade': 'Target Class Grade',
      'mirror_form_description': 'Activity Description (What was happening?)',
      'mirror_form_desc_ph': 'Describe the game taking place in the photo...',
      'mirror_form_submit_btn': 'Submit Proof to BRC Evaluator',
      'mirror_form_verify_status': 'VERIFICATION STATUS:',
      'mirror_form_stage_uploaded': 'Uploaded',
      'mirror_form_stage_ai': 'AI Auditing...',
      'mirror_form_stage_peer': 'Peer Reviewing...',
      'mirror_form_stage_verified': 'Verified ✓ Credit Earned!',
      'mirror_form_gemini_feedback': 'GEMINI AI VERIFIER AUDIT:',
      'mirror_form_history': 'PROOF OF APPLICATION HISTORY',
      'mirror_form_ai_notes': 'AI Evaluation Notes',
      'mirror_form_earned_badge': 'Earned Badge: %s',
      'progress_title': 'My Progress Graph',
      'progress_sub': 'My CPD Hours & Badge Milestones',
      'progress_completed_stat': 'Completed',
      'progress_remaining_stat': 'Remaining',
      'progress_badges_stat': 'Badges',
      'progress_rank_stat': 'CRC Rank',
      'progress_monthly_activity': 'MONTHLY HOURS ACTIVITY',
      'progress_nep_title': 'National Education Policy (NEP) CPD Hours',
      'progress_nep_desc': '%s out of 50 compulsory hours completed.',
      'progress_milestones_title': 'MY EARNED MILESTONES',
      'progress_requirement': 'Requires %s CPD hours',
      'progress_unlocked_date': 'Unlocked on %s',
      'progress_hours': '%s hrs',
      'settings_title': 'Settings',
      'settings_sub': 'Manage profile details & local operational states',
      'settings_language_title': 'App Language',
      'settings_teacher_id': 'TEACHER PROFILE',
      'settings_unassigned': 'Unassigned School',
      'settings_offline_title': 'Offline Mode',
      'settings_offline_desc':
          'Simulates remote local caching mechanisms offline',
      'settings_dev_status': 'SYSTEM STATUS',
      'settings_api_label': 'Gemini API validation status:',
      'settings_api_active': 'ACTIVE ✦',
      'settings_api_mock': 'LOCAL EMULATION',
      'settings_active_desc':
          'ApiKey verified. All app recommendations are parsed from live Gemini models.',
      'settings_mock_desc':
          'No live ApiKey detected. Running local emulation models to avoid network failures safely.',
      'settings_reset_btn': 'Logout & Reset Profile Data',
      'lang_title': 'Choose Your Language',
      'lang_sub':
          'All app titles and AI inputs will adjust to your regional language',
      'lang_continue': 'Continue',
      'profile_title': 'Setup Your Profile',
      'profile_sub':
          'Complete your teacher credentials to generate custom classroom syllabus maps',
      'profile_name': 'Teacher Name',
      'profile_school': 'School Name',
      'profile_district': 'District',
      'profile_state': 'State',
      'profile_chosen_lang': 'Chosen Language',
      'profile_complete_btn': 'Get Started',
      'signin_header': 'Sign In',
      'signin_sub':
          'Enter your credentials or choose a quick test profile below.',
      'signin_username_lbl': 'Teacher Name',
      'signin_username_ph': 'e.g., Meena Deshpande',
      'signin_school_code_lbl': 'School U-DISE Code',
      'signin_school_code_ph': 'e.g., 27240815102',
      'signin_password_lbl': 'Password',
      'signin_quick_demo': 'QUICK DEMO ACCOUNTS',
      'signin_submit': 'Sign In',
      'signin_new_here': 'New to Shikshak-Setu?',
      'signin_register_link': 'Register',
      'signin_err_fields': 'Please fill out all fields.',
      'landing_hero': 'Elevate Your Teaching Journey.',
      'landing_sub':
          'Bridging the gap between traditional methods and future-ready education.',
      'landing_dash_btn': 'Your Dashboard',
      'landing_login': 'Login',
      'landing_welcome_back': 'Welcome back, %s',
      'landing_sign_in': 'Sign In',
      'landing_register': 'Register',
      'landing_watch_demo': 'Watch App Demo',
      'landing_challenge_title': 'THE CHALLENGE',
      'landing_challenge_text':
          'India spends ₹3,200+ Cr annually on teacher training, yet <12% of teachers complete CPD meaningfully.',
      'landing_challenge_desc':
          'Shikshak-Setu aims to solve this by creating an instant, gamified, localization-friendly platform.',
      'landing_govt_spend': 'Govt Spending',
      'landing_cpd_completion': 'CPD Completion',
      'landing_nep_compliant': 'Fully Compliant',
      'landing_three_pillars': 'THREE PILLARS',
      'landing_three_pillars_sub':
          'Core modules engineered specifically for Indian classrooms',
      'landing_pillar1_title': 'Ask in Your Language',
      'landing_pillar1_desc':
          'AI-powered pedagogical support across 22 regional Indian languages.',
      'landing_pillar2_title': 'Learn from Next Door',
      'landing_pillar2_desc':
          'Connect with qualified expert teachers in your immediate cluster vicinity.',
      'landing_pillar3_title': 'Prove It, Earn It',
      'landing_pillar3_desc':
          'Gamified credentials. Take photos, get AI audit checks, and collect badges.',
      'landing_explore_title': 'QUICK EXPLORE HUB',
      'landing_explore_sub':
          'Tap on any card to understand our operational architecture',
      'landing_explore_skills': 'Skill Tests',
      'landing_explore_skills_desc':
          'Pedagogical assessment drills for real teaching scenarios.',
      'landing_explore_resources': 'Resource Hub',
      'landing_explore_resources_desc':
          'Access custom contextualized activity lesson planning cards.',
      'landing_explore_community': 'Community',
      'landing_explore_community_desc':
          'Localized peer discussions to scale educational excellence.',
      'landing_explore_archive': 'Architecture',
      'landing_explore_archive_desc':
          'Check technical telemetry routing Gemini outputs offline.',
      'app_title': 'Shikshak-Setu',
      'app_subtitle': 'Elevate Your Teaching Journey',
    },
    'Marathi': {
      'nav_home': 'मुख्यपृष्ठ',
      'nav_ask_ai': 'AI खेळा',
      'nav_cluster': 'समूह',
      'nav_mirror': 'दर्पण',
      'nav_progress': 'प्रगती',
      'nav_settings': 'सेटिंग्ज',
      'dash_greetings': 'नमस्ते, %s 👋',
      'dash_notifications': 'सूचना',
      'dash_offline_warning':
          'ऑफलाईन मोड सक्रिय आहे! स्थानिक पातळीवर सिम्युलेशन सुरू आहे.',
      'dash_cpd_target': 'वार्षिक ध्येय प्रगती',
      'dash_hours_completed': 'तास पूर्ण झाले',
      'dash_unlocked_badges': 'मिळालेले बॅजेस',
      'dash_todays_challenge': 'आजचे शैक्षणिक आव्हान',
      'dash_complete_module_btn': 'मॉड्यूल पूर्ण करा आणि १ तास कमवा',
      'dash_module_completed': 'यशस्वीरीत्या पूर्ण!',
      'dash_quick_actions': 'जलद पर्याय',
      'dash_action_ask': 'एआय विचारा',
      'dash_action_cluster': 'शिक्षक समूह',
      'dash_action_mirror': 'क्लास दर्पण',
      'dash_action_progress': 'माझी प्रगती',
      'dash_recent_modules': 'विभागनिहाय सूक्ष्म-प्रशिक्षणे',
      'dash_duration': '%s मि',
      'dash_diksha_sync': 'दीक्षा थेट समक्रमित (DIKSHA SYNC)',
      'dash_diksha_desc':
          'शिक्षण विभागाच्या दीक्षा पोर्टलवर तुमची प्रगती आणि क्रेडिट्स थेट समक्रमित करा.',
      'ask_ai_title': 'आज कक्षेत काय अडले?',
      'ask_ai_sub': '%s किंवा हिंदी वा इंग्रजी भाषेत त्वरित एआय सहाय्य मिळवा',
      'ask_ai_press_speak': 'समस्या बोलण्यासाठी दाबा',
      'ask_ai_msg_listening': 'तुमची समस्या बोला... ऐकत आहे',
      'ask_ai_recognizing': 'तुमची भाषा ओळखत आहे...',
      'ask_ai_text_place': 'नक्की काय अडचण येते आहे ते येथे स्पष्ट लिहा...',
      'ask_ai_submit_btn': 'एआय विचारा',
      'ask_ai_recent_queries': 'अलिकडचे शोध',
      'ask_ai_teaching_prescription': 'एआय अध्यापन शिफारसी आणि उत्तर',
      'ask_ai_recommended_reading': 'शिफारस केलेले प्रशिक्षण',
      'ask_ai_offline_error':
          'ऑफलाईन मोड चालू आहे. एआय वापरण्यासाठी कृपया सेटिंग्जमध्ये जाऊन ऑफलाईन मोड बंद करा.',
      'cluster_header_desc':
          'तुम्ही ब्लॉक रिसर्च सेंटर अंतर्गत स्थानिक समूह %s मध्ये प्रविष्ट आहात.',
      'cluster_joined': '%s शिक्षक जोडलेले',
      'cluster_map_title': 'माझा समूह नकाशा',
      'cluster_connected_count':
          'समूह नकाशा: २४ शाळांमधील शिक्षक एकमेकांशी जोडलेले आहेत',
      'cluster_recipes_feed': 'शिक्षकांचे यशस्वी प्रयोग',
      'cluster_share_fab': 'कृती शेअर करा',
      'cluster_dialog_title': 'आपला यशस्वी प्रयोग शेअर करा',
      'cluster_dialog_sub':
          'तुमचा प्रयोग इतर शिक्षकांसाठी समूह नकाशावर थेट जोडला जाईल.',
      'cluster_dialog_problem': 'वर्गात नक्की काय अडचण येत होती?',
      'cluster_dialog_problem_ph':
          'उदा: विद्यार्थ्यांना स्थानिक किंमत समजायला अडचण येत होती...',
      'cluster_dialog_solution': 'तुम्ही त्यावर काय सोपा उपाय केला?',
      'cluster_dialog_solution_ph':
          'उदा: काड्या पेटीच्या काड्या आणि रबर वापरून दशक-एकक सोपे केले...',
      'cluster_dialog_subject_lbl': 'विषय निवडा:',
      'cluster_dialog_cancel': 'रद्द करा',
      'cluster_dialog_submit': 'पाठवा',
      'mirror_title': 'क्लासरूम दर्पण',
      'mirror_sub':
          'शाळेतील प्रत्यक्ष वर्गातील उपक्रमाचे फोटो देऊन प्रमाणित क्रेडिट मिळवा',
      'mirror_upload_prompt': 'उपक्रमाचा फोटो अपलोड करा',
      'mirror_photo_selected': 'फोटो यशस्वीरित्या निवडला! ✓',
      'mirror_photo_desc':
          'कॅमेऱ्यातून फोटो घ्या किंवा गॅलरीतून ५ एमबी पर्यंत फाईल निवडा',
      'mirror_form_header': 'सादर तपशील',
      'mirror_form_subject': 'अभ्यासक्रम विषय',
      'mirror_form_grade': 'लक्ष्यित वर्ग',
      'mirror_form_description': 'उपक्रमाचे स्पष्ट वर्णन (नक्की काय घडले?)',
      'mirror_form_desc_ph':
          'फोटोमध्ये नक्की काय कृती चालू होती त्याचे वर्णन लिहा...',
      'mirror_form_submit_btn': 'BRC मूल्यमापकाकडे पुरावा पाठवा',
      'mirror_form_verify_status': 'पडताळणी स्थिती:',
      'mirror_form_stage_uploaded': 'अपलोड केले',
      'mirror_form_stage_ai': 'एआय तपासणी...',
      'mirror_form_stage_peer': 'समूह पुनरावलोकन...',
      'mirror_form_stage_verified': 'पडताळणी यशस्वी ✓ क्रेडिट मिळाले!',
      'mirror_form_gemini_feedback': 'GEMINI AI मूल्यमापन शेरा:',
      'mirror_form_history': 'सादर केलेले पडताळणी पुरावे',
      'mirror_form_ai_notes': 'एआय पडताळणी टिप्पणी',
      'mirror_form_earned_badge': 'मिळालेला बॅज: %s',
      'progress_title': 'माझा प्रगती आलेख',
      'progress_sub': 'माझे सिपिडी तास आणि बॅज प्रगती',
      'progress_completed_stat': 'पूर्ण',
      'progress_remaining_stat': 'बाकी',
      'progress_badges_stat': 'बॅजेस',
      'progress_rank_stat': 'समूह रँक',
      'progress_monthly_activity': 'मासिक तासांची आकडेवारी',
      'progress_nep_title': 'राष्ट्रीय शैक्षणिक धोरण (NEP) प्रगती तास',
      'progress_nep_desc': '५० अनिवार्य तासांपैकी %s तास पूर्ण.',
      'progress_milestones_title': 'संपादन केलेले महत्त्वाचे टप्पे',
      'progress_requirement': '%s तास आवश्यक',
      'progress_unlocked_date': '%s रोजी मिळाला',
      'progress_hours': '%s तास',
      'settings_title': 'समायोजन / सेटिंग्ज',
      'settings_sub': 'प्रोफाइल आणि ऑफलाईन स्थिती व्यवस्थापित करा',
      'settings_language_title': 'अ‍ॅपची भाषा (Language)',
      'settings_teacher_id': 'शिक्षक माहिती',
      'settings_unassigned': 'अनावृत्त शाळा',
      'settings_offline_title': 'ऑफलाईन मोड',
      'settings_offline_desc':
          'शाळेतील नेटवर्क नसताना स्थानिक सिम्युलेशन चालू ठेवावे',
      'settings_dev_status': 'सिस्टम उपलब्धता',
      'settings_api_label': 'Gemini API जोडणी स्थिती:',
      'settings_api_active': 'सक्रिय ✦',
      'settings_api_mock': 'स्थानिक इम्युलेशन',
      'settings_active_desc':
          'ApiKey कार्यरत आहे. तुमचे शोध थेट Gemini वरून विश्लेषित होतात.',
      'settings_mock_desc':
          'कोणताही लाइव्ह ApiKey आढळला नाही. स्थानिक इम्युलेशन वापरले जात आहे.',
      'settings_reset_btn': 'लॉगआउट करा आणि डेटा रीसेट करा',
      'lang_title': 'आपली भाषा निवडा',
      'lang_sub':
          'सर्व अ‍ॅप शीर्षके आणि एआय फीड्स निवडलेल्या प्रादेशिक भाषेत बदलतील',
      'lang_continue': 'पुढे जा',
      'profile_title': 'प्रोफाइल सेट करा',
      'profile_sub':
          'आपला अभ्यासक्रम आणि वर्ग रचना आधारित एआय मॅप तयार करण्यासाठी क्रेडेंशियल भरा',
      'profile_name': 'शिक्षक नाव',
      'profile_school': 'शाळेचे नाव',
      'profile_district': 'जिल्हा',
      'profile_state': 'राज्य',
      'profile_chosen_lang': 'निश्चित केलेली भाषा',
      'profile_complete_btn': 'सुरु करूया',
      'signin_header': 'लॉगिन करा',
      'signin_sub': 'तुमचे क्रेडेंशियल भरा किंवा क्विक टेस्ट प्रोफाइल निवडा.',
      'signin_username_lbl': 'शिक्षक नाव',
      'signin_username_ph': 'उदा. Meena Deshpande',
      'signin_school_code_lbl': 'शाळा U-DISE कोड',
      'signin_school_code_ph': 'उदा. 27240815102',
      'signin_password_lbl': 'पासवर्ड',
      'signin_quick_demo': 'क्विक लॉगिन',
      'signin_submit': 'लॉगिन करा',
      'signin_new_here': 'नवीन आहात?',
      'signin_register_link': 'नोंदणी करा',
      'signin_err_fields': 'कृपया सर्व फील्ड भरा.',
      'landing_hero': 'तुमचा शैक्षणिक प्रवास अधिक समृद्ध करा.',
      'landing_sub':
          'पारंपारिक अध्यापन पद्धती आणि भविष्यकालीन शिक्षण यामधील अंतर कमी करणे.',
      'landing_dash_btn': 'डॅशबोर्ड',
      'landing_login': 'लॉगिन',
      'landing_welcome_back': 'पुन्हा स्वागत आहे, %s',
      'landing_sign_in': 'लॉगिन करा',
      'landing_register': 'नोंदणी करा',
      'landing_watch_demo': 'पहा डेमो',
      'landing_challenge_title': 'पार्श्वभूमी / आव्हान',
      'landing_challenge_text':
          'भारत दरवर्षी शिक्षक प्रशिक्षणावर ₹३,२००+ कोटी खर्च करतो, तरीही १२% पेक्षा कमी शिक्षक अर्थपूर्णरित्या व्यावसायिक विकास पूर्ण करतात.',
      'landing_challenge_desc':
          'शिक्षक-सेतू प्रत्यक्ष पुराव्यांच्या आधारे कौशल्ये प्रमाणित करतो आणि शिक्षकांना स्थानिक पातळीवर सहाय्य करतो.',
      'landing_govt_spend': 'सरकारी खर्च',
      'landing_cpd_completion': 'पूर्णता दर',
      'landing_nep_compliant': 'एनइपी सुसंगत',
      'landing_three_pillars': 'मुख्य तीन स्तंभ',
      'landing_three_pillars_sub':
          'भारतीय वर्गात वापरण्यासाठी डिझाइन केलेली मुख्य मॉड्यूल',
      'landing_pillar1_title': 'आपल्या भाषेत विचारा',
      'landing_pillar1_desc':
          '२२ प्रादेशिक भारतीय भाषांमध्ये एआय-आधारित शैक्षणिक सहाय्य.',
      'landing_pillar2_title': 'शेजाऱ्यांकडून शिका (समूह)',
      'landing_pillar2_desc':
          'तुमच्या जवळच्या क्षेत्रातील तज्ज्ञ शिक्षकांशी जोडले जा.',
      'landing_pillar3_title': 'सिद्ध करा, कमवा (दर्पण)',
      'landing_pillar3_desc':
          'तुमच्या वर्गातील उपक्रमांचे फोटो घेऊन एआय फीडबॅक मिळवा आणि बॅज कमवा.',
      'landing_explore_title': 'अधिक माहिती मिळवा',
      'landing_explore_sub':
          'आमच्या प्रणालीची माहिती मिळवण्यासाठी खालील कार्ड्सवर टॅप करा',
      'landing_explore_skills': 'कौशल्य चाचणी',
      'landing_explore_skills_desc':
          'वास्तविक अध्यापन परिस्थितीवर आधारित चाचण्या.',
      'landing_explore_resources': 'संसाधन केंद्र',
      'landing_explore_resources_desc':
          'वर्गात राबवायच्या खेळांचे कार्ड्स शोधा.',
      'landing_explore_community': 'समुदाय',
      'landing_explore_community_desc': 'ज्ञान आणि उपक्रम एकमेकांना पोहोचवणे.',
      'landing_explore_archive': 'तांत्रिक रचना',
      'landing_explore_archive_desc':
          'एआय आणि स्थानिक व्यवस्थापन कसे चालते ते पहा.',
      'app_title': 'शिक्षक सेतु',
      'app_subtitle': 'तुमचा शैक्षणिक प्रवास अधिक समृद्ध करा',
    },
  };

  static const _marathiMonthMap = {
    'Apr': 'एप्रि',
    'May': 'मे',
    'Jun': 'जून',
    'Jul': 'जुलै',
    'Aug': 'ऑग',
    'Sep': 'सप्टें',
    'Oct': 'ऑक्टो',
  };

  static String localizeMonth(String month, String lang) {
    if (lang != 'Marathi') return month;
    return _marathiMonthMap[month] ?? month;
  }

  static String translate(
    String key,
    String language, [
    List<Object> args = const [],
  ]) {
    final activeLang = language == 'Marathi' ? 'Marathi' : 'English';
    final map = _translations[activeLang] ?? _translations['English']!;
    final template = map[key] ?? key;
    if (args.isEmpty) return template;
    try {
      var i = 0;
      return template.replaceAllMapped(
        RegExp(r'%s'),
        (match) => args[i++].toString(),
      );
    } catch (_) {
      return template;
    }
  }

  static String localizedModuleTitle(
    String title,
    String titleEn,
    String lang,
  ) {
    return lang == 'English' ? titleEn : title;
  }

  static String localizedBadgeTitle(String title, String lang) {
    if (lang == 'English') return title;
    const badgeMap = {
      'Phonics Champion': 'पायनियर फोनिक्स',
      'Math Tactile': 'गणित तज्ज्ञ',
      'Peer Contributor': 'समूह मार्गदर्शक',
      'Storyteller Pro': 'गोष्टकार प्रो',
      'Lab Master': 'प्रयोगशाळा मास्टर',
      'Mentor Pro': 'मेंटर प्रो',
      'Eco-Educator': 'पर्यावरण रक्षक',
      'Drama in Class': 'नाट्य प्रशिक्षण',
      'Digital Shikshak': 'डिजिटल शिक्षक',
      'Super Shikshak': 'सुपर शिक्षक',
      'NEP Explorer': 'एनइपी मार्गदर्शक',
      'FLN Guru': 'एफएलएन गुरू',
    };
    return badgeMap[title] ?? title;
  }
}
