import 'package:drift/drift.dart';

// ---------------------------------------------------------------------------
// Content tables: dropped and re-imported whenever the bundled content
// version changes (ADR-002). Never store user state here.
// ---------------------------------------------------------------------------

@DataClassName('ContentMetaRow')
class ContentMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('TrackRow')
class Tracks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get icon => text()();
  TextColumn get tint => text()();
  BoolColumn get isCore => boolean()();
  IntColumn get orderIndex => integer()();
  // v3 (course): part number and one-line summary.
  TextColumn get code => text().withDefault(const Constant(''))();
  TextColumn get summary => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

/// A course module: a group of lessons with a quiz and maybe an exercise.
@DataClassName('ModuleRow')
class Modules extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get trackId => text()();
  TextColumn get title => text()();
  TextColumn get refs => text().nullable()();
  IntColumn get orderIndex => integer()();
  BoolColumn get hasExercise => boolean()();
  IntColumn get quizSize => integer()();
  TextColumn get summaryJson => text()();
  TextColumn get lessonIdsJson => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TopicRow')
class Topics extends Table {
  TextColumn get id => text()();
  TextColumn get trackId => text()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  BoolColumn get isCore => boolean()();
  IntColumn get orderIndex => integer()();
  IntColumn get words => integer()();
  IntColumn get estMinutes => integer()();
  TextColumn get sourceUrl => text()();
  // v3 (course): lessons belong to modules and may not be written yet.
  TextColumn get moduleId => text().withDefault(const Constant(''))();
  TextColumn get code => text().withDefault(const Constant(''))();
  BoolColumn get available => boolean().withDefault(const Constant(true))();
  TextColumn get prereqJson => text().withDefault(const Constant('[]'))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SectionRow')
class Sections extends Table {
  TextColumn get id => text()();
  TextColumn get topicId => text()();
  TextColumn get title => text()();
  IntColumn get level => integer()();
  TextColumn get kind => text()();
  TextColumn get parentId => text().nullable()();
  IntColumn get orderIndex => integer()();
  IntColumn get words => integer()();
  TextColumn get blocksJson => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ContentImageRow')
class ContentImages extends Table {
  TextColumn get id => text()();
  TextColumn get file => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  TextColumn get avgColor => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CardRow')
class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get deck => text()();
  TextColumn get origin => text()();
  TextColumn get derivedKind => text().nullable()();
  TextColumn get topicId => text().nullable()();
  TextColumn get sectionId => text().nullable()();
  TextColumn get exerciseId => text().nullable()();
  IntColumn get orderIndex => integer()();
  TextColumn get frontJson => text()();
  TextColumn get backJson => text()();
  TextColumn get frontText => text()();
  TextColumn get backText => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuizQuestionRow')
class QuizQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get topicId => text()();
  TextColumn get kind => text()();
  TextColumn get promptJson => text()();
  TextColumn get optionsJson => text()();
  IntColumn get answer => integer()();
  TextColumn get sourceSectionId => text().nullable()();
  IntColumn get orderIndex => integer()();
  // v3: why the answer is right, and the lesson that teaches it.
  TextColumn get explanationJson => text().withDefault(const Constant('[]'))();
  TextColumn get lessonId => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExerciseRow')
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  IntColumn get orderIndex => integer()();
  TextColumn get coverImage => text().nullable()();
  TextColumn get relatedTopicsJson => text()();
  TextColumn get sourceUrl => text()();
  TextColumn get problemJson => text()();
  TextColumn get stepsJson => text()();
  // v3: owning module and self-assessment rubric.
  TextColumn get moduleId => text().nullable()();
  TextColumn get rubricJson => text().withDefault(const Constant('[]'))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GlossaryRow')
class Glossary extends Table {
  TextColumn get id => text()();
  TextColumn get term => text()();
  TextColumn get definition => text()();
  TextColumn get sectionId => text()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// User tables: versioned with Drift migrations and never dropped.
// They reference content only by stable string IDs.
// ---------------------------------------------------------------------------

@DataClassName('CardStateRow')
class CardStates extends Table {
  TextColumn get cardId => text()();
  TextColumn get state => text()(); // new | learning | review | relearning
  DateTimeColumn get dueAt => dateTime().nullable()();
  RealColumn get intervalDays => real().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  BoolColumn get suspended => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {cardId};
}

@DataClassName('ReviewLogRow')
class ReviewLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardId => text()();
  DateTimeColumn get reviewedAt => dateTime()();
  TextColumn get rating => text()();
  RealColumn get prevInterval => real()();
  RealColumn get newInterval => real()();
  RealColumn get prevEase => real()();
  RealColumn get newEase => real()();
  TextColumn get prevState => text()();
  IntColumn get prevRepetitions => integer()();
  IntColumn get prevLapses => integer()();
  DateTimeColumn get prevDueAt => dateTime().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
}

@DataClassName('SectionReadRow')
class SectionReads extends Table {
  TextColumn get sectionId => text()();
  DateTimeColumn get readAt => dateTime()();
  TextColumn get source => text()(); // auto | manual
  @override
  Set<Column> get primaryKey => {sectionId};
}

@DataClassName('TopicVisitRow')
class TopicVisits extends Table {
  TextColumn get topicId => text()();
  TextColumn get sectionId => text().nullable()();
  DateTimeColumn get visitedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {topicId};
}

@DataClassName('QuizAttemptRow')
class QuizAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get topicId => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  RealColumn get score => real().withDefault(const Constant(0))();
  TextColumn get answersJson => text().withDefault(const Constant('{}'))();
}

@DataClassName('ExerciseProgressRow')
class ExerciseProgress extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get status => text()(); // not_started | in_progress | completed
  TextColumn get stepNotesJson => text().withDefault(const Constant('{}'))();
  TextColumn get revealedStepsJson =>
      text().withDefault(const Constant('[]'))();
  IntColumn get selfRating => integer().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {exerciseId};
}

@DataClassName('BookmarkRow')
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get targetType =>
      text()(); // topic | section | card | exercise | image
  TextColumn get targetId => text()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  List<Set<Column>> get uniqueKeys => [
    {targetType, targetId},
  ];
}

@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get targetType => text().nullable()();
  TextColumn get targetId => text().nullable()();
  TextColumn get quoteText => text().nullable()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // Schema v2 (Notes feature).
  /// highlight | note | figure
  TextColumn get kind => text().withDefault(const Constant('note'))();
  TextColumn get topicId => text().nullable()();
  TextColumn get sectionId => text().nullable()();

  /// JSON list of text anchors: [{"b": blockId, "s": start, "e": end, "t": text}].
  TextColumn get anchors => text().nullable()();

  /// Highlight color name (yellow, green, blue, pink, purple).
  TextColumn get color => text().nullable()();

  /// File name of an image copied into the app's note-media folder.
  TextColumn get imagePath => text().nullable()();
  TextColumn get imageCaption => text().nullable()();
  RealColumn get imageAspect => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyActivityRow')
class DailyActivity extends Table {
  TextColumn get day => text()(); // yyyy-MM-dd (study day, 04:00 rollover)
  IntColumn get reviews => integer().withDefault(const Constant(0))();
  IntColumn get newCards => integer().withDefault(const Constant(0))();
  IntColumn get sectionsRead => integer().withDefault(const Constant(0))();
  IntColumn get quizAnswers => integer().withDefault(const Constant(0))();
  IntColumn get exercisesCompleted =>
      integer().withDefault(const Constant(0))();
  IntColumn get studySeconds => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {day};
}

@DataClassName('RecentSearchRow')
class RecentSearches extends Table {
  TextColumn get query => text()();
  DateTimeColumn get lastUsedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {query};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('AnalyticsEventRow')
class AnalyticsQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get propsJson => text()();
  DateTimeColumn get createdAt => dateTime()();
}
