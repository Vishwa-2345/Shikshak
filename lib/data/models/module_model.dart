class Module {
  final String id;
  final String title;
  final String titleEn;
  final String subject;
  final String grade;
  final String duration;
  final String language;
  final double rating;
  final String approach;
  final String whyMatched;
  final bool isCompleted;

  const Module({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.subject,
    required this.grade,
    required this.duration,
    required this.language,
    required this.rating,
    this.approach = '',
    this.whyMatched = '',
    this.isCompleted = false,
  });

  Module copyWith({bool? isCompleted}) {
    return Module(
      id: id,
      title: title,
      titleEn: titleEn,
      subject: subject,
      grade: grade,
      duration: duration,
      language: language,
      rating: rating,
      approach: approach,
      whyMatched: whyMatched,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
