import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:neurolearn/data/content.dart';
import 'package:neurolearn/engine/engine.dart';
import 'package:neurolearn/models.dart';

void main() {
  test('BKT rises on correct, falls on wrong', () {
    expect(Bkt.update(0.3, true), greaterThan(0.3));
    expect(Bkt.update(0.5, false), lessThan(0.5 + 0.15));
    expect(Bkt.update(0.5, false), lessThan(Bkt.update(0.5, true)));
    var p = 0.3;
    for (var i = 0; i < 10; i++) { p = Bkt.update(p, true); }
    expect(p, greaterThan(0.9));
  });
  test('adaptive difficulty', () {
    expect(Adaptive.difficulty(TopicStat(mastery: 0.3)), 1);
    expect(Adaptive.difficulty(TopicStat(mastery: 0.6)), 2);
    expect(Adaptive.difficulty(TopicStat(mastery: 0.9)), 3);
    expect(Adaptive.difficulty(TopicStat(mastery: 0.3, rightRun: 3)), 2);
    expect(Adaptive.difficulty(TopicStat(mastery: 0.9, wrongRun: 2)), 2);
  });
  test('SM-2 intervals', () {
    final c = SrsCard();
    Srs.review(c, true, 0);
    expect(c.intervalDays, 1);
    Srs.review(c, true, 0);
    expect(c.intervalDays, 3);
    Srs.review(c, true, 0);
    expect(c.intervalDays, greaterThan(6));
    Srs.review(c, false, 0);
    expect(c.intervalDays, 1);
  });
  test('generated questions are valid', () {
    final r = Random(1);
    for (final t in ['math_frac', 'math_pct', 'math_lin', 'math_geo']) {
      for (var i = 0; i < 100; i++) {
        final q = QGen.generate(t, 2, r);
        expect(q, isNotNull, reason: t);
      }
    }
  });
  test('question bank integrity', () {
    final ids = <String>{};
    for (final q in baseQuestions) {
      expect(ids.add(q.id), true, reason: q.id);
      expect(q.choices.contains(q.answer), true, reason: q.id);
      expect(q.choices.toSet().length, q.choices.length, reason: q.id);
      topicById(q.topic);
    }
    for (final t in topics) {
      for (final d in [1, 2, 3]) {
        expect(baseQuestions.where((q) => q.topic == t.id && q.diff == d).isNotEmpty, true, reason: '${t.id} $d');
      }
      for (final p in t.prereqs) { topicById(p); }
    }
  });
  test('math eval', () {
    expect(MathEval.tryEval('(12+8)*3'), 60);
    expect(MathEval.tryEval('2^3+1'), 9);
    expect(MathEval.tryEval('abc'), isNull);
    expect(MathEval.tryEval('1/0'), isNull);
  });
  test('tutor', () {
    expect(Tutor.reply('2x+5=17', 'steps', false, {}), contains('x = 6'));
    expect(Tutor.reply('x - 3 = 4', 'steps', false, {}), contains('x = 7'));
    expect(Tutor.reply('(12+8)*3', 'steps', false, {}), contains('60'));
    expect(Tutor.reply('explain fractions', 'steps', false, {}), contains('Fractions'));
    expect(Tutor.reply('who won the world cup', 'steps', false, {}), contains('can\'t answer'));
  });
  test('recommender explains and orders prerequisites', () {
    final p = Profile(subjects: ['math']);
    final recs = Recommender.recommend(p, {'math_frac': TopicStat(mastery: 0.2, attempts: 3)}, {}, baseQuestions, 0);
    expect(recs.first.kind, anyOf('prereq', 'practice'));
    expect(recs.every((r) => r.reasonEn.isNotEmpty), true);
    final path = Recommender.path(p, {});
    expect(path.indexOf('math_frac') < path.indexOf('math_lin'), true);
  });
}
