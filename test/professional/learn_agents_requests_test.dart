import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/professional/learning_service.dart';
import 'package:second_careers/services/professional/notifications_service.dart';
import 'package:second_careers/services/professional/scout_service.dart';

import '../support/recording_client.dart';

void main() {
  group('learn requests match the web', () {
    late RecordingBackend backend;
    late LearningService service;

    setUp(() {
      backend = RecordingBackend(replies: {
        '/professional_community': (_) => {'error_code': 0, 'data': <Object>[]},
        '/register_for_listing': (_) => {'error_code': 200, 'data': {}},
        '/store_chat_answers': (_) => {'error_code': 200, 'data': {}},
        '/chatbot_events_opened': (_) => {'error_code': 0},
      });
      service = LearningService(backend.api);
    });

    test('marketplace is two GETs: /get_marketplace and /get_training_data', () async {
      backend.replies['/get_marketplace'] = (_) => {'error_code': 200, 'data': {}};
      backend.replies['/get_training_data'] = (_) => {'error_code': 200, 'data': {'data': <Object>[]}};
      await service.fetchMarketplace();
      expect(backend.requests.map((r) => '${r.method} ${r.path}'), unorderedEquals(['GET /get_marketplace', 'GET /get_training_data']));
    });

    test('event detail posts slug and page_from', () async {
      backend.replies['/get_listing_view'] = (_) => {'error_code': 200, 'data': {}};
      await service.fetchEventDetail('abc', pageFrom: 'book_and_pay');
      expect(backend.requests.single.json, {'slug': 'abc', 'page_from': 'book_and_pay'});
    });

    test('on-demand list posts page_number 1', () async {
      await service.fetchOnDemand();
      expect(backend.requests.single.path, '/professional_community');
      expect(backend.requests.single.json, {'page_number': 1});
    });

    test('register, chat answers and the chatbot ping', () async {
      await service.register({'listing_id': 1, 'slug': 's', 'is_free': true});
      await service.storeChatAnswers(listingId: 1, slug: 's', chats: const [
        {'message_from': 'navi', 'message': 'Hi'},
      ]);
      await service.notifyChatbotOpened(1);
      final json = {for (final r in backend.requests) r.path: r.json};
      expect(json['/register_for_listing'], {'listing_id': 1, 'slug': 's', 'is_free': true});
      expect(json['/store_chat_answers'], {
        'listing_id': 1,
        'slug': 's',
        'chats': [
          {'message_from': 'navi', 'message': 'Hi'},
        ],
      });
      expect(json['/chatbot_events_opened'], {'event_type': 'internal', 'id': 1});
    });
  });

  group('agents requests match the web', () {
    late RecordingBackend backend;
    late ScoutService service;

    setUp(() {
      backend = RecordingBackend(replies: {
        '/job_scout_chat': (_) => {'error_code': 0, 'data': {'message': 'hi', 'session_id': 's1'}},
        '/get_job_scout_results': (_) => {'error_code': 0, 'data': {'days': <Object>[], 'total_pages': 2}},
        '/get_job_scout_saved_jobs': (_) => {'error_code': 0, 'data': {'jobs': <Object>[], 'total_pages': 1}},
      });
      service = ScoutService(backend.api);
    });

    test('chat init sends only the flag; a step sends session_id and msg', () async {
      await service.chat(flag: 'init');
      await service.chat(flag: 'step', sessionId: 's1', message: 'hello');
      expect(backend.requests[0].json, {'flag': 'init'});
      expect(backend.requests[1].json, {'flag': 'step', 'session_id': 's1', 'msg': 'hello'});
    });

    test('past searches: GET with page_number and logger in the query', () async {
      await service.fetchPastSearches(page: 3);
      final r = backend.requests.single;
      expect(r.method, 'GET');
      expect(r.path, '/get_job_scout_results');
      expect(r.query, {'page_number': '3', 'logger': 'false'});
    });

    test('saved jobs: GET with page_number, search_text and logger', () async {
      await service.fetchSavedJobs(page: 2, search: 'cfo');
      expect(backend.requests.single.query, {'page_number': '2', 'search_text': 'cfo', 'logger': 'false'});
    });

    test('save, unsave, feedback, download log and tab log bodies', () async {
      await service.setSaved(4, save: true);
      await service.setSaved(4, save: false);
      await service.sendFeedback(4, thumb: 'down', reasons: ['x']);
      await service.logDownload(searchId: 'sid', pageFrom: 'past_result');
      await service.logTabVisit();
      final saves = backend.to('/job_scout_save_job');
      expect(saves[0].json, {'job_id': 4, 'save': true});
      expect(saves[1].json, {'job_id': 4, 'save': false});
      expect(backend.to('/job_scout_job_feedback').single.json, {'job_id': 4, 'reasons': ['x'], 'thumb_type': 'down'});
      expect(backend.to('/job_scout_download_logs').single.json, {'search_id': 'sid', 'page_from': 'past_result'});
      expect(backend.to('/2c_agents_tab_log').single.json, <String, dynamic>{});
    });

    test('search start posts the web payload; polling is a GET with search_id', () async {
      backend.replies['/professional_job_recommendations'] = (r) => {'error_code': 0, 'data': {'search_id': 'z'}};
      await service.startSearch({'isFromProfile': false, 'session_id': 's1', 'chatbot_type': 'response_api', 'processor': 'response_api'});
      await service.pollSearch('z');
      expect(backend.requests[0].method, 'POST');
      expect(backend.requests[0].json['processor'], 'response_api');
      expect(backend.requests[1].method, 'GET');
      expect(backend.requests[1].query, {'search_id': 'z'});
    });
  });

  group('notifications requests match the web', () {
    test('list is a GET; deleting one sends its id, deleting all sends an empty id', () async {
      final backend = RecordingBackend(replies: {'/professional_notifications': (_) => {'error_code': 0, 'data': <Object>[]}});
      final service = NotificationsService(backend.api);
      await service.fetch();
      await service.delete(id: '7');
      await service.delete();
      expect(backend.requests[0].method, 'GET');
      expect(backend.requests[0].path, '/professional_notifications');
      expect(backend.requests[1].json, {'notification_id': '7'});
      expect(backend.requests[2].json, {'notification_id': ''});
    });
  });
}
