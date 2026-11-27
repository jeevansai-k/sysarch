import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/services/progress_calculator.dart';

void main() {
  TopicProgress p(TopicProgressInput i) => ProgressCalculator.topic(i);

  test('lessons only: weight renormalizes to 100%', () {
    final r = p(
      const TopicProgressInput(
        sectionsTotal: 4,
        sectionsRead: 2,
        hasActivity: true,
      ),
    );
    expect(r.value, closeTo(0.5, 1e-9));
    expect(r.status, TopicStatus.inProgress);
  });

  test('opening a topic alone never counts', () {
    final r = p(const TopicProgressInput(sectionsTotal: 4, sectionsRead: 0));
    expect(r.value, 0);
    expect(r.status, TopicStatus.notStarted);
  });

  test('all components weighted 40/30/20/10', () {
    final r = p(
      const TopicProgressInput(
        sectionsTotal: 2,
        sectionsRead: 2, // 1.0 * .4
        cardScores: [1, 0], // 0.5 * .3
        quizBest: (exists: true, best: 0.5), // .5 * .2
        exercisesTotal: 2,
        exercisesCompleted: 1, // .5 * .1
      ),
    );
    expect(r.value, closeTo(0.4 + 0.15 + 0.1 + 0.05, 1e-9));
    expect(r.status, TopicStatus.inProgress);
  });

  test('completed needs ≥ 90%, every section read and a passing quiz', () {
    final done = p(
      const TopicProgressInput(
        sectionsTotal: 3,
        sectionsRead: 3,
        cardScores: [1, 1, 0.5],
        quizBest: (exists: true, best: 0.9),
      ),
    );
    expect(done.status, TopicStatus.completed);
    final failedQuiz = p(
      const TopicProgressInput(
        sectionsTotal: 3,
        sectionsRead: 3,
        cardScores: [1, 1, 1],
        quizBest: (exists: true, best: 0.6),
      ),
    );
    expect(failedQuiz.status, TopicStatus.inProgress);
  });

  test('card score: unseen 0, seen 0.5, mature 1', () {
    expect(ProgressCalculator.cardScore(seen: false, intervalDays: 30), 0);
    expect(ProgressCalculator.cardScore(seen: true, intervalDays: 3), 0.5);
    expect(ProgressCalculator.cardScore(seen: true, intervalDays: 21), 1);
  });

  test('overall is the mean over core topics', () {
    const a = TopicProgress(
      value: 1,
      status: TopicStatus.completed,
      lessons: 1,
    );
    const b = TopicProgress(
      value: 0,
      status: TopicStatus.notStarted,
      lessons: 0,
    );
    expect(ProgressCalculator.overall([a, b]), 0.5);
    expect(ProgressCalculator.overall([]), 0);
  });
}
