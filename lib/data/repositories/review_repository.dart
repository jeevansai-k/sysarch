import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/models/blocks.dart';
import '../../domain/services/reading_rule.dart';
import '../../domain/services/sm2.dart';
import '../db/app_database.dart';

/// A recall card with its schedule.
class ReviewCard {
  const ReviewCard({
    required this.id,
    required this.deck,
    required this.lessonId,
    required this.front,
    required this.back,
    required this.schedule,
  });
  final String id;

  /// Module ID.
  final String deck;
  final String? lessonId;
  final List<ContentBlock> front;
  final List<ContentBlock> back;
  final CardSchedule schedule;

  bool get isNew => schedule.phase == CardPhase.fresh;
}

/// Counts for the Review hub and Today.
class ReviewSummary {
  const ReviewSummary({
    required this.due,
    required this.newAvailable,
    required this.forecast,
    required this.reviewedToday,
    required this.byDeck,
  });

  /// Cards due now (learning and review).
  final int due;

  /// New cards that may be introduced today (after the daily limit).
  final int newAvailable;

  /// Cards due on each of the next 14 study days (index 0 = tomorrow).
  final List<int> forecast;
  final int reviewedToday;

  /// Module ID → (due, new) counts.
  final Map<String, ({int due, int fresh})> byDeck;

  int get total => due + newAvailable;
}

/// Spaced-repetition reviews over the course's recall cards. New cards are
/// introduced only from lessons the learner has started reading.
class ReviewRepository {
  ReviewRepository(this.db, {this.clock = const SystemClock()});
  final AppDatabase db;
  final Clock clock;

  static CardSchedule scheduleOf(CardStateRow? r) => r == null
      ? CardSchedule.fresh
      : CardSchedule(
          phase: CardPhase.parse(r.state),
          intervalDays: r.intervalDays,
          ease: r.easeFactor,
          repetitions: r.repetitions,
          lapses: r.lapses,
          dueAt: r.dueAt,
        );

  /// Lessons with at least one read section.
  Future<Set<String>> _startedLessons() async {
    final rows = await db
        .customSelect(
          'SELECT DISTINCT s.topic_id AS t FROM section_reads r '
          'JOIN sections s ON s.id = r.section_id',
          readsFrom: {db.sectionReads, db.sections},
        )
        .get();
    return {for (final r in rows) r.read<String>('t')};
  }

  Future<int> _newIntroducedToday() async {
    final row = await (db.select(
      db.dailyActivity,
    )..where((d) => d.day.equals(studyDayKey(clock.now())))).getSingleOrNull();
    return row?.newCards ?? 0;
  }

  /// Every card with its state (cards of unwritten lessons do not exist).
  Future<List<(CardRow, CardStateRow?)>> _all({String? deck}) async {
    final q = db.select(db.cards).join([
      leftOuterJoin(db.cardStates, db.cardStates.cardId.equalsExp(db.cards.id)),
    ]);
    if (deck != null) q.where(db.cards.deck.equals(deck));
    q.orderBy([OrderingTerm.asc(db.cards.orderIndex)]);
    final rows = await q.get();
    return [
      for (final r in rows)
        (r.readTable(db.cards), r.readTableOrNull(db.cardStates)),
    ];
  }

  ReviewCard _card(CardRow c, CardStateRow? s) => ReviewCard(
    id: c.id,
    deck: c.deck,
    lessonId: c.topicId,
    front: ContentBlock.listFromJson(jsonDecode(c.frontJson)),
    back: ContentBlock.listFromJson(jsonDecode(c.backJson)),
    schedule: scheduleOf(s),
  );

  /// Today's session: due cards first (oldest due first), then new cards up
  /// to [newPerDay] (minus those already introduced today).
  Future<List<ReviewCard>> session({
    required int newPerDay,
    String? deck,
    int maxReviews = 200,
  }) async {
    final now = clock.now();
    final started = await _startedLessons();
    final all = await _all(deck: deck);
    final due = [
      for (final (c, s) in all)
        if (s != null &&
            !s.suspended &&
            s.state != 'new' &&
            s.dueAt != null &&
            !s.dueAt!.isAfter(now))
          _card(c, s),
    ]..sort((a, b) => a.schedule.dueAt!.compareTo(b.schedule.dueAt!));
    final room = (newPerDay - await _newIntroducedToday()).clamp(0, newPerDay);
    final fresh = [
      for (final (c, s) in all)
        if ((s == null || s.state == 'new') && started.contains(c.topicId))
          _card(c, s),
    ].take(deck == null ? room : newPerDay).toList();
    return [...due.take(maxReviews), ...fresh];
  }

  Future<ReviewSummary> summary({required int newPerDay}) async {
    final now = clock.now();
    final started = await _startedLessons();
    final all = await _all();
    final today = studyDay(now);
    final forecast = List<int>.filled(14, 0);
    final byDeck = <String, ({int due, int fresh})>{};
    var due = 0, fresh = 0;
    for (final (c, s) in all) {
      final deck = byDeck[c.deck] ?? (due: 0, fresh: 0);
      if (s != null && s.state != 'new' && !s.suspended && s.dueAt != null) {
        if (!s.dueAt!.isAfter(now)) {
          due++;
          byDeck[c.deck] = (due: deck.due + 1, fresh: deck.fresh);
        } else {
          final d = studyDay(s.dueAt!).difference(today).inDays - 1;
          if (d >= 0 && d < 14) forecast[d]++;
        }
      } else if ((s == null || s.state == 'new') &&
          started.contains(c.topicId)) {
        fresh++;
        byDeck[c.deck] = (due: deck.due, fresh: deck.fresh + 1);
      }
    }
    final introduced = await _newIntroducedToday();
    final activity = await (db.select(
      db.dailyActivity,
    )..where((d) => d.day.equals(studyDayKey(now)))).getSingleOrNull();
    return ReviewSummary(
      due: due,
      newAvailable: fresh.clamp(
        0,
        (newPerDay - introduced).clamp(0, newPerDay),
      ),
      forecast: forecast,
      reviewedToday: activity?.reviews ?? 0,
      byDeck: byDeck,
    );
  }

  /// Applies [rating]; returns the review-log row ID (for undo).
  Future<int> rate(
    ReviewCard card,
    Rating rating, {
    Duration took = Duration.zero,
  }) async {
    final now = clock.now();
    final before = card.schedule;
    final after = Sm2Scheduler.rate(before, rating, now, cardId: card.id);
    return db.transaction(() async {
      await db
          .into(db.cardStates)
          .insertOnConflictUpdate(
            CardStatesCompanion.insert(
              cardId: card.id,
              state: after.phase.dbName,
              dueAt: Value(after.dueAt),
              intervalDays: Value(after.intervalDays),
              easeFactor: Value(after.ease),
              repetitions: Value(after.repetitions),
              lapses: Value(after.lapses),
              lastReviewedAt: Value(now),
            ),
          );
      final id = await db
          .into(db.reviewLog)
          .insert(
            ReviewLogCompanion.insert(
              cardId: card.id,
              reviewedAt: now,
              rating: rating.name,
              prevInterval: before.intervalDays,
              newInterval: after.intervalDays,
              prevEase: before.ease,
              newEase: after.ease,
              prevState: before.phase.dbName,
              prevRepetitions: before.repetitions,
              prevLapses: before.lapses,
              prevDueAt: Value(before.dueAt),
              durationMs: Value(took.inMilliseconds),
            ),
          );
      await db.customStatement(
        'INSERT INTO daily_activity(day, reviews, new_cards) VALUES (?, 1, ?) '
        'ON CONFLICT(day) DO UPDATE SET reviews = reviews + 1, '
        'new_cards = new_cards + excluded.new_cards',
        [studyDayKey(now), before.phase == CardPhase.fresh ? 1 : 0],
      );
      return id;
    });
  }

  /// Reverts the review [logId]: restores the card's previous state.
  Future<void> undo(int logId) async {
    await db.transaction(() async {
      final log = await (db.select(
        db.reviewLog,
      )..where((l) => l.id.equals(logId))).getSingleOrNull();
      if (log == null) return;
      if (log.prevState == 'new') {
        await (db.delete(
          db.cardStates,
        )..where((s) => s.cardId.equals(log.cardId))).go();
      } else {
        await (db.update(
          db.cardStates,
        )..where((s) => s.cardId.equals(log.cardId))).write(
          CardStatesCompanion(
            state: Value(log.prevState),
            dueAt: Value(log.prevDueAt),
            intervalDays: Value(log.prevInterval),
            easeFactor: Value(log.prevEase),
            repetitions: Value(log.prevRepetitions),
            lapses: Value(log.prevLapses),
          ),
        );
      }
      await (db.delete(db.reviewLog)..where((l) => l.id.equals(logId))).go();
      await db.customStatement(
        'UPDATE daily_activity SET reviews = MAX(reviews - 1, 0), '
        'new_cards = MAX(new_cards - ?, 0) WHERE day = ?',
        [log.prevState == 'new' ? 1 : 0, studyDayKey(log.reviewedAt)],
      );
    });
  }

  /// Emits whenever card states change (for refreshing counts).
  /// Due times of every scheduled card (past ones are due now). Used to
  /// plan the study reminder.
  Future<List<DateTime>> dueTimes() async {
    final rows =
        await (db.select(db.cardStates)..where(
              (s) =>
                  s.state.isNotValue('new') &
                  s.suspended.equals(false) &
                  s.dueAt.isNotNull(),
            ))
            .get();
    return [for (final r in rows) r.dueAt!];
  }

  /// Reviews since [since]: how many, and how many were rated Good or Easy.
  Future<({int total, int recalled})> retention(DateTime since) async {
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS n, '
          "COALESCE(SUM(CASE WHEN rating IN ('good','easy') THEN 1 ELSE 0 END), 0) AS ok "
          'FROM review_log WHERE reviewed_at >= ?',
          variables: [Variable.withDateTime(since)],
          readsFrom: {db.reviewLog},
        )
        .getSingle();
    return (total: row.read<int>('n'), recalled: row.read<int>('ok'));
  }

  Stream<int> watchChanges() => db
      .customSelect(
        'SELECT COUNT(*) AS n FROM card_states',
        readsFrom: {db.cardStates, db.sectionReads, db.cards},
      )
      .watch()
      .map((rows) => rows.first.read<int>('n'));
}
