import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/services/reading_rule.dart';
import '../db/app_database.dart';

/// The learner's state for one design exercise.
class ExerciseState {
  const ExerciseState({
    required this.status,
    required this.notes,
    required this.revealed,
    required this.rubric,
  });
  static const empty = ExerciseState(
    status: 'not_started',
    notes: {},
    revealed: {},
    rubric: {},
  );

  /// not_started | in_progress | completed
  final String status;

  /// Step ID → the learner's own answer.
  final Map<String, String> notes;

  /// Steps whose model answer has been shown.
  final Set<String> revealed;

  /// Rubric item index → met.
  final Set<int> rubric;

  bool get completed => status == 'completed';
}

/// Quiz and exam attempts, and design-exercise work.
class PracticeRepository {
  PracticeRepository(this.db, {this.clock = const SystemClock()});
  final AppDatabase db;
  final Clock clock;

  /// Records a finished quiz or exam. [key] is a module ID, `exam-<partId>`
  /// or `exam-final`. [answers] maps question ID → chosen option.
  Future<void> saveAttempt({
    required String key,
    required DateTime startedAt,
    required double score,
    required Map<String, int> answers,
  }) async {
    await db
        .into(db.quizAttempts)
        .insert(
          QuizAttemptsCompanion.insert(
            topicId: key,
            startedAt: startedAt,
            completedAt: Value(clock.now()),
            score: Value(score),
            answersJson: Value(jsonEncode(answers)),
          ),
        );
    await _bumpActivity(quizAnswers: answers.length);
  }

  /// Counts practice toward the day's activity (streaks and insights).
  Future<void> _bumpActivity({
    int quizAnswers = 0,
    int exercisesCompleted = 0,
  }) => db.customStatement(
    'INSERT INTO daily_activity(day, quiz_answers, exercises_completed) '
    'VALUES (?, ?, ?) ON CONFLICT(day) DO UPDATE SET '
    'quiz_answers = quiz_answers + excluded.quiz_answers, '
    'exercises_completed = exercises_completed + excluded.exercises_completed',
    [studyDayKey(clock.now()), quizAnswers, exercisesCompleted],
  );

  /// Best finished score per quiz/exam key.
  Stream<Map<String, double>> watchBestScores() => db
      .customSelect(
        'SELECT topic_id, MAX(score) AS best FROM quiz_attempts '
        'WHERE completed_at IS NOT NULL GROUP BY topic_id',
        readsFrom: {db.quizAttempts},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows)
            r.read<String>('topic_id'): r.read<double>('best'),
        },
      );

  Future<ExerciseState> exercise(String id) async {
    final r = await (db.select(
      db.exerciseProgress,
    )..where((e) => e.exerciseId.equals(id))).getSingleOrNull();
    if (r == null) return ExerciseState.empty;
    final rubric = r.selfRating ?? 0;
    return ExerciseState(
      status: r.status,
      notes: (jsonDecode(r.stepNotesJson) as Map).cast<String, String>(),
      revealed: {...(jsonDecode(r.revealedStepsJson) as List).cast<String>()},
      rubric: {
        for (var i = 0; i < 31; i++)
          if (rubric & (1 << i) != 0) i,
      },
    );
  }

  Future<void> saveExercise(String id, ExerciseState s) async {
    final mask = s.rubric.fold(0, (m, i) => i < 31 ? m | (1 << i) : m);
    final now = clock.now();
    final before = await (db.select(
      db.exerciseProgress,
    )..where((e) => e.exerciseId.equals(id))).getSingleOrNull();
    await db
        .into(db.exerciseProgress)
        .insertOnConflictUpdate(
          ExerciseProgressCompanion.insert(
            exerciseId: id,
            status: s.status,
            stepNotesJson: Value(jsonEncode(s.notes)),
            revealedStepsJson: Value(jsonEncode(s.revealed.toList()..sort())),
            selfRating: Value(mask),
            completedAt: Value(s.completed ? now : null),
            updatedAt: now,
          ),
        );
    if (s.completed && before?.status != 'completed') {
      await _bumpActivity(exercisesCompleted: 1);
    }
  }

  /// Exercise ID → status.
  Stream<Map<String, String>> watchExerciseStatuses() => db
      .select(db.exerciseProgress)
      .watch()
      .map((rows) => {for (final r in rows) r.exerciseId: r.status});
}
