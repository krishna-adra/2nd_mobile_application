/// One tappable answer inside a Job Scout chat message.
class ScoutOption {
  const ScoutOption({required this.label, required this.value});

  final String label;
  final String value;

  @override
  bool operator ==(Object other) =>
      other is ScoutOption && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);
}

/// A chat message split into readable paragraphs and option buttons.
class ScoutParsedMessage {
  const ScoutParsedMessage({
    this.paragraphs = const [],
    this.options = const [],
    this.isHtml = false,
  });

  final List<String> paragraphs;
  final List<ScoutOption> options;
  final bool isHtml;
}

/// Value of the confirm button that starts the search.
const String kScoutConfirmValue = 'Confirm & Search';
const String kScoutStartOverValue = 'Start Over';

/// Questions answered with exactly one option; any other question lets the
/// user pick several (web: `SINGLE_SELECT_QUESTIONS` in `ChatbotMessage.js`).
const List<String> kScoutSingleSelectQuestions = [
  "I've narrowed down the results based on your selection. Would you like to check out job opportunities in other industries too?",
  "Here's a quick summary of your job search preferences:",
  'Your job opportunities are ready and displayed on the right! Now, let\'s refine your results.',
  'Your filters have been reset! Your job opportunities are still displayed on the right. Let\'s set your preferences again to narrow down the results.',
  "I've found roles that could be a good match for your profile! Want to narrow down the results further? Choose a filter to explore more options. You can always come back and update your preferences later.",
  'Looks like these are all the jobs available based on your current preferences! Would you like to try different preferences to explore more opportunities, or continue with the results available?',
  'Would you like to explore more opportunities by changing your preferences, or keep the jobs matching your current preferences?',
  'Choose a filter to get started. You can revisit and change your preferences anytime to explore more opportunities.',
  'Would you like to narrow down your job results further or start over with all filters reset?',
  "I've filtered jobs based on your selection! Would you like to explore more options to narrow down the results, or start over with all filters reset?",
];

final RegExp _htmlTag = RegExp(r'</?[a-z][\s\S]*>', caseSensitive: false);
final RegExp _optionButton = RegExp(
  r'''<button\b[^>]*?data-value\s*=\s*(?:"([^"]*)"|'([^']*)')[^>]*>([\s\S]*?)</button>''',
  caseSensitive: false,
);
final RegExp _paragraph = RegExp(
  r'<p\b[^>]*>([\s\S]*?)</p>',
  caseSensitive: false,
);
final RegExp _anyTag = RegExp(r'<[^>]+>');
final RegExp _confirmButton = RegExp(
  r'''data-value=["']Confirm (?:&|&amp;) Search["']''',
  caseSensitive: false,
);

String _decode(String text) => text
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&nbsp;', ' ');

String _plain(String html) => _decode(html.replaceAll(_anyTag, '')).trim();

/// Whether [message] carries HTML markup rather than plain text.
bool isScoutHtmlMessage(String message) => _htmlTag.hasMatch(message);

/// Splits a chatbot HTML message into paragraphs and `button[data-value]`
/// options (web: `parseMessageHtml`). Plain text comes back as one paragraph.
ScoutParsedMessage parseScoutMessage(String message) {
  if (!isScoutHtmlMessage(message)) {
    final text = message.replaceAll(r'\n', '\n').trim();
    return ScoutParsedMessage(paragraphs: text.isEmpty ? const [] : [text]);
  }
  final options = [
    for (final m in _optionButton.allMatches(message))
      ScoutOption(
        label: _plain(m[3] ?? ''),
        value: _decode(m[1] ?? m[2] ?? ''),
      ),
  ];
  final paragraphs = [
    for (final m in _paragraph.allMatches(message))
      if (_plain(m[1] ?? '').isNotEmpty) _plain(m[1] ?? ''),
  ];
  return ScoutParsedMessage(
    paragraphs: paragraphs,
    options: options,
    isHtml: true,
  );
}

/// True when [message] is waiting for the user to press "Confirm & Search".
bool isScoutConfirmPending(String message) => _confirmButton.hasMatch(message);

/// Whether the options of [message] allow several picks.
bool isScoutMultiSelect(String message) {
  final text = message.toLowerCase();
  return !kScoutSingleSelectQuestions.any(
    (q) => text.contains(q.toLowerCase()),
  );
}

/// Adds [value] to [selected], or removes it when already there.
List<String> toggleScoutOption(List<String> selected, String value) =>
    selected.contains(value)
    ? [
        for (final v in selected)
          if (v != value) v,
      ]
    : [...selected, value];

/// The answer sent for a multi-select: values joined by ", " (web: lines
/// of the input joined by ", ").
String joinScoutAnswer(List<String> selected) =>
    selected.map((v) => v.trim()).where((v) => v.isNotEmpty).join(', ');
