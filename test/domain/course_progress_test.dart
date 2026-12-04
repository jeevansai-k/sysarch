import 'package:flutter_test/flutter_test.dart';
import 'package:sysarch/domain/models/content.dart';
import 'package:sysarch/domain/services/course_progress.dart';

TopicSummary lesson(
  String id,
  String module,
  int order, {
  bool available = true,
}) => TopicSummary(
  id: id,
  trackId: 'p',
  title: id,
  summary: '',
  isCore: false,
  order: order,
  estMinutes: 10,
  sectionCount: 2,
  code: '1.1.${order + 1}',
  moduleId: module,
  available: available,
);

CourseOverview overview({
  Set<String> read = const {},
  Map<String, double> quiz = const {},
  Map<String, String> exercises = const {},
}) => CourseOverview(
  parts: const [
    Track(
      id: 'p',
      title: 'P',
      icon: 'gauge',
      tint: 'blue',
      isCore: true,
      order: 0,
    ),
  ],
  modules: const [
    CourseModule(
      id: 'm',
      code: '1.1',
      trackId: 'p',
      title: 'M',
      order: 0,
      hasExercise: true,
      quizSize: 6,
      summary: [],
      lessonIds: ['a', 'b', 'c'],
    ),
  ],
  lessons: [
    lesson('b', 'm', 1),
    lesson('a', 'm', 0),
    lesson('c', 'm', 2, available: false),
  ],
  lessonSections: const {
    'a': ['a.1', 'a.2'],
    'b': ['b.1', 'b.2'],
  },
  readSections: read,
  quizBest: quiz,
  exerciseStatus: exercises,
);

void main() {
  test('lessons are sorted by course order; next is the first unfinished', () {
    final o = overview(read: {'a.1', 'a.2'});
    expect(o.lessons.map((l) => l.id), ['a', 'b', 'c']);
    expect(o.lessonDone('a'), isTrue);
    expect(o.lessonValue('b'), 0);
    expect(o.nextLesson()!.id, 'b');
    expect(o.lessonAfter('a')!.id, 'b');
  });

  test('unwritten lessons are never suggested', () {
    final o = overview(read: {'a.1', 'a.2', 'b.1', 'b.2'});
    expect(o.nextLesson(), isNull);
  });

  test('module completes only with lessons, quiz pass and exercise', () {
    final m = overview().modules.single;
    var p = overview(read: {'a.1', 'a.2', 'b.1', 'b.2'}).moduleProgress(m);
    expect(p.lessonsDone, 2);
    expect(p.status, CourseStatus.inProgress); // lesson c not done
    p = overview(quiz: {'m': 0.65}).moduleProgress(m);
    expect(p.quizPassed, isFalse);
    expect(p.status, CourseStatus.inProgress);
    p = overview(quiz: {'m': 0.8}).moduleProgress(m);
    expect(p.quizPassed, isTrue);
  });

  test('module value weights lessons, quiz and exercise', () {
    final o = overview(
      read: {'a.1', 'a.2'},
      quiz: {'m': 1.0},
      exercises: {'m-exercise': 'completed'},
    );
    final p = o.moduleProgress(o.modules.single);
    // lessons 1/3 × .6 + quiz .25 + exercise .15 = 0.6
    expect(p.value, closeTo(0.6, 1e-9));
  });
}
