/// A pre-screening question an employer attached to a job.
class JobQuestion {
  const JobQuestion({required this.id, required this.text});

  factory JobQuestion.fromJson(Map<String, dynamic> json) => JobQuestion(
    id: (json['id'] ?? '').toString(),
    text: (json['custom_pre_screen_ques'] ?? '').toString(),
  );

  final String id;
  final String text;
}
