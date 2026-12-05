import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../db/app_database.dart';

/// A saved item. Lessons are saved as `topic` targets.
class Bookmark {
  const Bookmark({
    required this.targetType,
    required this.targetId,
    required this.createdAt,
  });

  final String targetType;
  final String targetId;
  final DateTime createdAt;
}

/// Saved lessons (and, later, other items). Saving twice is a no-op.
class BookmarksRepository {
  BookmarksRepository(this.db, {this.clock = const SystemClock()});

  final AppDatabase db;
  final Clock clock;

  static const lesson = 'topic';

  /// All bookmarks, newest first.
  Stream<List<Bookmark>> watchAll() =>
      (db.select(db.bookmarks)..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                Bookmark(
                  targetType: r.targetType,
                  targetId: r.targetId,
                  createdAt: r.createdAt,
                ),
            ],
          );

  Stream<bool> watchIsSaved(String targetType, String targetId) =>
      (db.select(db.bookmarks)..where(
            (t) =>
                t.targetType.equals(targetType) & t.targetId.equals(targetId),
          ))
          .watch()
          .map((rows) => rows.isNotEmpty);

  Future<bool> isSaved(String targetType, String targetId) async =>
      (await (db.select(db.bookmarks)..where(
                (t) =>
                    t.targetType.equals(targetType) &
                    t.targetId.equals(targetId),
              ))
              .get())
          .isNotEmpty;

  Future<void> save(String targetType, String targetId) => db
      .into(db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          targetType: targetType,
          targetId: targetId,
          createdAt: clock.now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> remove(String targetType, String targetId) =>
      (db.delete(db.bookmarks)..where(
            (t) =>
                t.targetType.equals(targetType) & t.targetId.equals(targetId),
          ))
          .go();

  /// Saves or removes; returns whether the item is saved afterwards.
  Future<bool> toggle(String targetType, String targetId) async {
    if (await isSaved(targetType, targetId)) {
      await remove(targetType, targetId);
      return false;
    }
    await save(targetType, targetId);
    return true;
  }
}
