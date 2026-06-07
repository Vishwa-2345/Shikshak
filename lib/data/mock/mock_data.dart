import 'package:shikshak_setu/data/models/badge_model.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/data/models/peer_recipe_model.dart';
import 'package:shikshak_setu/data/models/poa_model.dart';
import 'package:shikshak_setu/data/models/teacher_model.dart';

class MockData {
  static const teacher = Teacher(
    name: 'Meena Deshpande',
    school: 'Zilla Parishad Primary School No. 14',
    district: 'Nagpur',
    state: 'Maharashtra',
    language: 'Marathi',
    languageScript: 'मराठी',
    cpdCompleted: 28,
    cpdTarget: 50,
    cluster: 'Nagpur CRC Cluster',
    clusterSize: 24,
    badgesEarned: 3,
  );

  static const modules = [
    Module(
      id: 'm1',
      title: 'संख्या समज - भाग समज करा',
      titleEn: 'Understanding Fractions',
      subject: 'Maths',
      grade: 'Grade 5',
      duration: '3 min',
      language: 'मराठी',
      rating: 4.5,
      approach:
          'चित्र रंगवून किंवा सोप्या पट्टी घड्या घालून प्रत्यक्ष भाग समजायला लावणे.',
      whyMatched:
          'Recommends visual separation patterns for conceptual understanding.',
    ),
    Module(
      id: 'm2',
      title: 'दगड मोजणी - वजाबाकी',
      titleEn: 'Stone Counting for Subtraction',
      subject: 'Maths',
      grade: 'Grade 3',
      duration: '4 min',
      language: 'English',
      rating: 4.8,
      approach:
          'मैदानातील प्रत्यक्ष छोटे दगड आणि मणी वापरून वजाबाकीचा खेळ खेळणे.',
      whyMatched: 'Provides a highly tactile method of subtracting quantities.',
    ),
    Module(
      id: 'm3',
      title: 'स्वर-व्यंजन ओळख - ध्वनी खेळ',
      titleEn: 'Phonics Sound Game',
      subject: 'Hindi',
      grade: 'Grade 2',
      duration: '2 min',
      language: 'हिंदी',
      rating: 4.3,
      approach:
          'प्रत्येक वर्णासाठी टाळी किंवा शरीराचे हातवारे यांच्या साह्याने ध्वनी ओळखण्याची कृती.',
      whyMatched: 'Engages students using active multisensory sound tracking.',
    ),
    Module(
      id: 'm4',
      title: 'जल चक्र - खडू कृती',
      titleEn: 'Water Cycle Chalk Activity',
      subject: 'EVS',
      grade: 'Grade 4',
      duration: '5 min',
      language: 'English',
      rating: 4.6,
      approach:
          'मैदानावर खडूने मोठे चित्र काढून विद्यार्थ्यांना बाष्पीभवन आणि पाऊस खेळायला लावणे.',
      whyMatched: 'Combines physical group play with physical sciences.',
    ),
  ];

  static const recipes = [
    PeerRecipe(
      id: 'pr1',
      problem: 'Class 4 boys distracted during reading time',
      solution: 'Paired reading with 2-min standing activity every 10 min.',
      teacher: 'Suresh Kamble',
      school: 'GPS Wardha',
      thumbsUp: 14,
      isNew: true,
      subject: 'English',
    ),
    PeerRecipe(
      id: 'pr2',
      problem: 'Students confusing + and - signs',
      solution:
          'Red for minus, green for plus on blackboard for 3 weeks. Errors dropped 80%.',
      teacher: 'Priya Nakade',
      school: 'ZP School Amravati',
      thumbsUp: 9,
      isNew: false,
      subject: 'Maths',
    ),
    PeerRecipe(
      id: 'pr3',
      problem: 'Low Monday morning attendance',
      solution:
          '5-minute storytelling circle every Monday. Attendance improved significantly.',
      teacher: 'Anita Bhosale',
      school: 'GPS Yavatmal No.3',
      thumbsUp: 22,
      isNew: false,
      subject: 'Social Studies',
    ),
  ];

  static const badges = [
    Badge(
      id: 'b1',
      emoji: '🏅',
      title: 'Phonics Champion',
      cpdRequirement: 5,
      isEarned: true,
      earnedDate: '12 Dec 2025',
    ),
    Badge(
      id: 'b2',
      emoji: '🔢',
      title: 'Math Tactile',
      cpdRequirement: 10,
      isEarned: true,
      earnedDate: '28 Feb 2026',
    ),
    Badge(
      id: 'b3',
      emoji: '🤝',
      title: 'Peer Contributor',
      cpdRequirement: 15,
      isEarned: true,
      earnedDate: '15 Apr 2026',
    ),
    Badge(
      id: 'b4',
      emoji: '📖',
      title: 'Storyteller Pro',
      cpdRequirement: 5,
      isEarned: false,
    ),
    Badge(
      id: 'b5',
      emoji: '🧪',
      title: 'Lab Master',
      cpdRequirement: 20,
      isEarned: false,
    ),
    Badge(
      id: 'b6',
      emoji: '👩‍🏫',
      title: 'Mentor Pro',
      cpdRequirement: 25,
      isEarned: false,
    ),
    Badge(
      id: 'b7',
      emoji: '🌳',
      title: 'Eco-Educator',
      cpdRequirement: 30,
      isEarned: false,
    ),
    Badge(
      id: 'b8',
      emoji: '🎭',
      title: 'Drama in Class',
      cpdRequirement: 35,
      isEarned: false,
    ),
    Badge(
      id: 'b9',
      emoji: '💻',
      title: 'Digital Shikshak',
      cpdRequirement: 40,
      isEarned: false,
    ),
    Badge(
      id: 'b10',
      emoji: '⚡',
      title: 'Super Shikshak',
      cpdRequirement: 45,
      isEarned: false,
    ),
    Badge(
      id: 'b11',
      emoji: '🏆',
      title: 'NEP Explorer',
      cpdRequirement: 50,
      isEarned: false,
    ),
    Badge(
      id: 'b12',
      emoji: '🌟',
      title: 'FLN Guru',
      cpdRequirement: 60,
      isEarned: false,
    ),
  ];

  static const monthlyCpdHours = {
    'Apr': 2.0,
    'May': 3.0,
    'Jun': 4.0,
    'Jul': 5.0,
    'Aug': 6.0,
    'Sep': 4.0,
    'Oct': 4.0,
  };

  static const mockPoASubmissions = [
    PoASubmission(
      id: 'mock_poa_1',
      subject: 'Maths',
      grade: 'Grade 3',
      description: 'दगड मोजणी खेळ घेत असताना मुलांचे काढलेले फोटो.',
      status: 'Verified',
      timestamp: 'Yesterday, 10:45 AM',
      aiFeedback: 'उत्कृष्ट उपक्रम! खडू आणि खेळातून मुले जलद गतीने शिकू शकतात.',
      predictedBadge: 'Math Tactile',
      progressPercent: 1.0,
    ),
  ];

  static const recentQueries = [
    'Class 5 अपूर्णांक समजावणे',
    'English phonics games for Grade 2',
    'गणित वजाबाकी सोपे खेळ',
  ];
}
