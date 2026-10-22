/// How the employer chose to start (web: `post_job_option`).
enum PostMode {
  newJob('Post a new job'),
  template('Use previously posted job template'),
  draft('Use draft');

  const PostMode(this.value);

  /// The label the web keeps and the payload logic switches on.
  final String value;

  static PostMode fromValue(String value) =>
      values.firstWhere((m) => m.value == value, orElse: () => newJob);
}

/// The wizard pages after the start page. The backend saves a draft after
/// [basics], [skills] and [questions] (its `step` is the index + 1).
enum PostStage { how, basics, skills, questions, review }
