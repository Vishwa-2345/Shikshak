class Teacher {
  final String name;
  final String school;
  final String district;
  final String state;
  final String language;
  final String languageScript;
  final int cpdCompleted;
  final int cpdTarget;
  final String cluster;
  final int clusterSize;
  final int badgesEarned;

  const Teacher({
    required this.name,
    required this.school,
    required this.district,
    required this.state,
    required this.language,
    required this.languageScript,
    required this.cpdCompleted,
    required this.cpdTarget,
    required this.cluster,
    required this.clusterSize,
    required this.badgesEarned,
  });

  Teacher copyWith({
    String? name,
    String? school,
    String? district,
    String? state,
    String? language,
    String? languageScript,
    int? cpdCompleted,
    int? cpdTarget,
    String? cluster,
    int? clusterSize,
    int? badgesEarned,
  }) {
    return Teacher(
      name: name ?? this.name,
      school: school ?? this.school,
      district: district ?? this.district,
      state: state ?? this.state,
      language: language ?? this.language,
      languageScript: languageScript ?? this.languageScript,
      cpdCompleted: cpdCompleted ?? this.cpdCompleted,
      cpdTarget: cpdTarget ?? this.cpdTarget,
      cluster: cluster ?? this.cluster,
      clusterSize: clusterSize ?? this.clusterSize,
      badgesEarned: badgesEarned ?? this.badgesEarned,
    );
  }
}
