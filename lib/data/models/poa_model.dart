class PoASubmission {
  final String id;
  final String subject;
  final String grade;
  final String description;
  final String? imagePath;
  final String status;
  final String timestamp;
  final String? aiFeedback;
  final String? predictedBadge;
  final double progressPercent;

  const PoASubmission({
    required this.id,
    required this.subject,
    required this.grade,
    required this.description,
    this.imagePath,
    required this.status,
    required this.timestamp,
    this.aiFeedback,
    this.predictedBadge,
    required this.progressPercent,
  });

  PoASubmission copyWith({
    String? status,
    double? progressPercent,
    String? aiFeedback,
    String? predictedBadge,
  }) {
    return PoASubmission(
      id: id,
      subject: subject,
      grade: grade,
      description: description,
      imagePath: imagePath,
      status: status ?? this.status,
      timestamp: timestamp,
      aiFeedback: aiFeedback ?? this.aiFeedback,
      predictedBadge: predictedBadge ?? this.predictedBadge,
      progressPercent: progressPercent ?? this.progressPercent,
    );
  }
}
