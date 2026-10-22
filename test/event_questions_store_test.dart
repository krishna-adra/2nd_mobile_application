import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/api/api_exception.dart';
import 'package:second_careers/services/professional/learning_service.dart';
import 'package:second_careers/store/professional/event_questions_store.dart';

class _FakeLearning implements LearningService {
  Map<String, Object?>? saved;
  ApiException? failure;

  @override
  Future<void> storeChatAnswers({required int listingId, required String slug, required List<Map<String, String>> chats}) async {
    if (failure != null) throw failure!;
    saved = {'listing_id': listingId, 'slug': slug, 'chats': chats};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

EventQuestionsStore _store(_FakeLearning service, {bool isFree = true}) => EventQuestionsStore(
      service,
      listingId: 7,
      slug: 'ai-for-boards',
      questions: const ['Q1?', 'Q2?'],
      isFree: isFree,
      typingDelay: Duration.zero,
    );

void main() {
  test('asks one question at a time, then closes with the thank-you', () async {
    final store = _store(_FakeLearning());
    await store.start();
    expect(store.messages.map((m) => m.text), ['Q1?']);
    expect(store.activeStep, 1);
    await store.answer('  Grow  ');
    expect(store.messages.map((m) => m.text), ['Q1?', 'Grow', 'Q2?']);
    expect(store.activeStep, 2);
    expect(store.isCompleted, isFalse);
    await store.skip();
    expect(store.messages[3].text, kSkipAnswerText);
    expect(store.isCompleted, isTrue);
    expect(store.activeStep, 3);
    expect(store.messages.last.fromUser, isFalse);
    expect(store.messages.last.text, contains('confirm your spot'));
    expect(store.canAnswer, isFalse);
  });

  test('paid events close with the payment wording', () async {
    final store = _store(_FakeLearning(), isFree: false);
    await store.start();
    await store.skip();
    await store.skip();
    expect(store.messages.last.text, contains('complete payment'));
  });

  test('an empty answer is rejected and does not advance', () async {
    final store = _store(_FakeLearning());
    await store.start();
    await store.answer('   ');
    expect(store.inputError, kEmptyAnswerMessage);
    expect(store.messages.length, 1);
    await store.answer('ok');
    expect(store.inputError, isNull);
  });

  test('submit sends the web payload shape and reports success', () async {
    final service = _FakeLearning();
    final store = _store(service);
    await store.start();
    await store.answer('Grow');
    await store.skip();
    expect(await store.submit(), isTrue);
    expect(service.saved!['listing_id'], 7);
    expect(service.saved!['slug'], 'ai-for-boards');
    final chats = service.saved!['chats']! as List;
    expect(chats.first, {'message_from': 'navi', 'message': 'Q1?'});
    expect(chats[1], {'message_from': 'user', 'message': 'Grow'});
    expect(chats.length, 5);
  });

  test('submit before the chat is done does nothing', () async {
    final service = _FakeLearning();
    final store = _store(service);
    await store.start();
    expect(await store.submit(), isFalse);
    expect(service.saved, isNull);
  });

  test('a failed submit keeps the chat open with the server message', () async {
    final service = _FakeLearning()..failure = const ApiException('Could not save', code: 400);
    final store = _store(service);
    await store.start();
    await store.skip();
    await store.skip();
    expect(await store.submit(), isFalse);
    expect(store.submitError, 'Could not save');
    expect(store.isSubmitting, isFalse);
    service.failure = null;
    expect(await store.submit(), isTrue);
    expect(store.submitError, isNull);
  });
}
