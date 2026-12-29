import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/scout_job.dart';
import 'package:second_careers/models/professional/scout_search.dart';
import 'package:second_careers/services/professional/scout_service.dart';
import 'package:second_careers/store/professional/scout_store.dart';
import 'package:second_careers/utils/scout_message_html.dart';

Map<String, dynamic> _job(int id, {String tag = '', String reason = '', String saved = ''}) => {
  'id': id,
  'job_title': 'Job $id',
  'match_tag': tag,
  'similar_reason': reason,
  'saved_status': saved,
};

class _FakeService implements ScoutService {
  _FakeService(this.steps);

  final List<ScoutChatTurn> steps;
  final List<String> sent = [];
  int searches = 0;
  int remaining = 3;

  @override
  Future<ScoutUsage> fetchUsage() async => ScoutUsage(remaining: remaining, resetAt: '');

  @override
  Future<ScoutChatTurn> chat({required String flag, String sessionId = '', String message = ''}) async {
    if (flag == 'init') return const ScoutChatTurn(message: 'Hi', isComplete: false, sessionId: 's1');
    sent.add(message);
    return steps.removeAt(0);
  }

  @override
  Future<ScoutSearchStart> startSearch({required String sessionId, required bool fromProfile}) async {
    searches++;
    return const ScoutSearchStart(searchId: 'abc');
  }

  @override
  Future<ScoutPollResult> pollSearch(String searchId) async => ScoutPollResult(
    ScoutPollOutcome.finished,
    jobs: [ScoutJob.fromJson(_job(1))],
    message: 'Here you go',
    jobRole: 'Data Lead',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const String _confirmHtml =
    '<p>Pick one</p><button data-value="Confirm &amp; Search">Confirm &amp; Search</button><button data-value="Start Over">Start Over</button>';

void main() {
  group('match tags', () {
    test('only Best match shows its own badge; others show the similar reason', () {
      final best = ScoutJob.fromJson(_job(1, tag: 'Best match', reason: 'ignored'));
      expect(best.matchBadge, 'Best match');
      expect(best.reasonBadge, '');

      final good = ScoutJob.fromJson(_job(2, tag: 'Good match', reason: 'Same sector'));
      expect(good.matchBadge, '');
      expect(good.reasonBadge, 'Same sector');

      final none = ScoutJob.fromJson(_job(3));
      expect(none.matchBadge, '');
      expect(none.reasonBadge, '');
    });

    test('Close match is flagged and saved status is read', () {
      final close = ScoutJob.fromJson(_job(4, tag: 'Close match', reason: 'Related', saved: 'saved'));
      expect(close.isCloseMatch, isTrue);
      expect(close.isSaved, isTrue);
      expect(close.copyWith(thumb: 'up').matchTag, 'Close match');
    });
  });

  group('filtered and other split', () {
    test('either key marks the filter flow active, even when empty', () {
      expect(ScoutFilterResults.fromJson({'filtered_results': []}).isActive, isTrue);
      expect(ScoutFilterResults.fromJson({'other_results': []}).isActive, isTrue);
      expect(ScoutFilterResults.fromJson({'message': 'x'}).isActive, isFalse);
    });

    test('count is the filtered jobs, else the other jobs', () {
      final both = ScoutFilterResults.fromJson({
        'filtered_results': [_job(1), _job(2)],
        'other_results': [_job(3)],
      });
      expect(both.displayedCount, 2);
      final onlyOther = ScoutFilterResults.fromJson({
        'filtered_results': [],
        'other_results': [_job(3)],
      });
      expect(onlyOther.displayedCount, 1);
    });

    test('chips keep the web order with seniority last and drop blanks', () {
      final f = ScoutFilterResults.fromJson({
        'filtered_results': [],
        'selected_work_arrangement': ['Remote'],
        'selected_employment_type': ['Full-time'],
        'selected_industries': ['Finance', ''],
        'selected_seniority': ['Senior'],
      });
      expect(f.chips, ['Remote', 'Full-time', 'Finance', 'Senior']);
    });

    test('a chat turn carries the filters, completion and queued status', () {
      final turn = ScoutChatTurn.fromJson({
        'message': 'm',
        'session_id': 's',
        'status': 'queued',
        'search_id': 'q1',
        'chat_completed': true,
        'filtered_results': [_job(1)],
        'selected_seniority': ['Mid'],
      });
      expect(turn.isQueued, isTrue);
      expect(turn.chatCompleted, isTrue);
      expect(turn.searchId, 'q1');
      expect(turn.filters.chips, ['Mid']);
    });
  });

  group('search responses', () {
    test('a 202 with partial jobs keeps polling and shows them', () {
      final r = ScoutService.parseProcessing({
        'status': 'processing',
        'jobs': [_job(1)],
      });
      expect(r.outcome, ScoutPollOutcome.pending);
      expect(r.jobs.length, 1);
      expect(ScoutService.parseProcessing({'status': 'failed'}).outcome, ScoutPollOutcome.stopped);
      expect(ScoutService.parseProcessing({'status': 'queued'}).outcome, ScoutPollOutcome.pending);
    });

    test('a finished search reads jobs, role, closing message and filters', () {
      final r = ScoutService.parseFinishedSearch({
        'jobs': [_job(1), _job(2)],
        'job_role': 'Lead',
        'message': 'Done',
        'filtered_results': [_job(1)],
        'other_results': [_job(2)],
      }, 'fallback');
      expect(r.jobs.length, 2);
      expect(r.jobRole, 'Lead');
      expect(r.message, 'Done');
      expect(r.filters.isActive, isTrue);
      expect(ScoutService.parseFinishedSearch([_job(1)], 'msg').message, 'msg');
    });
  });

  group('chat message html', () {
    test('paragraphs and option buttons are split', () {
      final parsed = parseScoutMessage(_confirmHtml);
      expect(parsed.isHtml, isTrue);
      expect(parsed.paragraphs, ['Pick one']);
      expect(parsed.options.map((o) => o.value), ['Confirm & Search', 'Start Over']);
    });

    test('plain text is one paragraph without options', () {
      final parsed = parseScoutMessage(r'Hello\nthere');
      expect(parsed.isHtml, isFalse);
      expect(parsed.options, isEmpty);
      expect(parsed.paragraphs.single, 'Hello\nthere');
    });

    test('confirm pending is detected', () {
      expect(isScoutConfirmPending(_confirmHtml), isTrue);
      expect(isScoutConfirmPending('<p>x</p>'), isFalse);
    });

    test('known single-select questions allow one pick, others several', () {
      expect(
        isScoutMultiSelect(
          'Choose a filter to get started. You can revisit and change your preferences anytime to explore more opportunities.',
        ),
        isFalse,
      );
      expect(isScoutMultiSelect('Which industries?'), isTrue);
    });

    test('multi-select toggles and joins with commas', () {
      var picked = toggleScoutOption(const [], 'Remote');
      picked = toggleScoutOption(picked, 'Hybrid');
      expect(joinScoutAnswer(picked), 'Remote, Hybrid');
      expect(toggleScoutOption(picked, 'Remote'), ['Hybrid']);
    });
  });

  group('store', () {
    test('a step reply fills the filters and chat completion; confirm locks the input', () async {
      final service = _FakeService([
        ScoutChatTurn.fromJson({
          'message': _confirmHtml,
          'session_id': 's1',
          'chat_completed': true,
          'filtered_results': [_job(1)],
          'selected_seniority': ['Senior'],
        }),
      ]);
      final store = ScoutStore(service);
      await store.start();
      await store.sendMessage('data lead');
      expect(store.hasFilterResults, isTrue);
      expect(store.filters.chips, ['Senior']);
      expect(store.chatCompleted, isTrue);
      expect(store.isConfirmPending, isTrue);
    });

    test('options picked in a multi-select are sent as one answer when the box is empty', () async {
      final service = _FakeService([const ScoutChatTurn(message: 'ok', isComplete: false, sessionId: 's1')]);
      final store = ScoutStore(service);
      await store.start();
      store.toggleOption('Remote');
      store.toggleOption('Hybrid');
      await store.sendMessage('');
      expect(service.sent, ['Remote, Hybrid']);
      expect(store.selectedOptions, isEmpty);
    });

    test('a queued reply starts the search, asking once on the last run', () async {
      final service = _FakeService([
        ScoutChatTurn.fromJson({'message': 'Searching', 'session_id': 's1', 'status': 'queued'}),
      ])..remaining = 1;
      final store = ScoutStore(service);
      var asked = 0;
      store.confirmLastRun = () async {
        asked++;
        return true;
      };
      await store.start();
      await store.sendMessage('go');
      expect(asked, 1);
      expect(service.searches, 1);
      expect(store.jobs.length, 1);
      expect(store.jobRole, 'Data Lead');
      expect(store.messages.last.text, 'Here you go');
    });

    test('declining the last-run confirmation does not search', () async {
      final service = _FakeService([
        ScoutChatTurn.fromJson({'message': 'Searching', 'session_id': 's1', 'status': 'queued'}),
      ])..remaining = 1;
      final store = ScoutStore(service)..confirmLastRun = () async => false;
      await store.start();
      await store.sendMessage('go');
      expect(service.searches, 0);
    });

    test('Confirm and Search on the last run asks first and is not asked again', () async {
      final service = _FakeService([
        ScoutChatTurn.fromJson({'message': 'Searching', 'session_id': 's1', 'status': 'queued'}),
      ])..remaining = 1;
      var asked = 0;
      final store = ScoutStore(service)
        ..confirmLastRun = () async {
          asked++;
          return true;
        };
      await store.start();
      await store.selectOption(kScoutConfirmValue);
      expect(asked, 1);
      expect(service.sent, [kScoutConfirmValue]);
      expect(service.searches, 1);
    });
  });
}
