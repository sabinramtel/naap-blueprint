import 'package:flutter_test/flutter_test.dart';
import 'package:naap/data/help_questions.dart';

void main() {
  test('empty search shows every question (US-023)', () {
    expect(HelpQuestions.search('  ').length, HelpQuestions.all.length);
  });

  test('search matches questions and answers, ignoring case', () {
    final found = HelpQuestions.search('PASSWORD');
    expect(found.isNotEmpty, isTrue);
    expect(found.every((h) => '${h.question} ${h.answer}'.toLowerCase().contains('password')), isTrue);
  });

  test('a word nobody used finds nothing', () {
    expect(HelpQuestions.search('zzzz').isEmpty, isTrue);
  });
}
