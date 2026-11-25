import 'blocks.dart';

enum SectionKind { lesson, tradeoffs, furtherReading }

class Track {
  Track({
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.core,
    required this.order,
  });
  final String id;
  final String title;
  final String icon;
  final String tint;
  final bool core;
  final int order;
  final topicIds = <String>[];

  Json toJson() => {
    'id': id,
    'title': title,
    'icon': icon,
    'tint': tint,
    'core': core,
    'order': order,
    'topics': topicIds,
  };
}

class Section {
  Section({
    required this.id,
    required this.topicId,
    required this.title,
    required this.level,
    required this.kind,
    required this.anchor,
    required this.blocks,
    this.parentId,
  });
  final String id;
  final String topicId;
  final String title;

  /// 0 for the overview, otherwise the depth below the topic heading (1, 2…).
  final int level;
  final SectionKind kind;

  /// GitHub anchor of the source heading (null for the overview).
  final String? anchor;
  final String? parentId;
  List<Block> blocks;

  String get plainText => blocks.map((b) => b.text).join('\n');
  int get words => wordCount(plainText);

  Json toJson() => {
    'id': id,
    'title': title,
    'level': level,
    'kind': kind.name,
    if (parentId != null) 'parent': parentId,
    'words': words,
    if (anchor != null) 'sourceAnchor': anchor,
    'blocks': [for (final b in blocks) b.toJson()],
  };
}

class Topic {
  Topic({
    required this.id,
    required this.trackId,
    required this.title,
    required this.anchor,
    required this.core,
    required this.order,
  });
  final String id;
  final String trackId;
  final String title;
  final String anchor;
  final bool core;
  final int order;
  final sections = <Section>[];
  String summary = '';

  int get words => sections.fold(0, (a, s) => a + s.words);
  int get estMinutes => (words / 200).ceil().clamp(1, 999);

  Json toJson({required String sourceBaseUrl}) => {
    'id': id,
    'track': trackId,
    'title': title,
    'summary': summary,
    'core': core,
    'order': order,
    'words': words,
    'estMinutes': estMinutes,
    'sourceUrl': '$sourceBaseUrl#$anchor',
    'sections': [for (final s in sections) s.toJson()],
  };
}

enum CardOrigin { anki, derived }

class Card {
  Card({
    required this.id,
    required this.deck,
    required this.origin,
    required this.front,
    required this.back,
    required this.order,
    this.topicId,
    this.sectionId,
    this.exerciseId,
    this.derivedKind,
  });
  final String id;
  final String deck;
  final CardOrigin origin;
  List<Block> front;
  List<Block> back;
  final int order;
  String? topicId;
  String? sectionId;
  String? exerciseId;
  final String? derivedKind;

  String get frontText => front.map((b) => b.text).join('\n');
  String get backText => back.map((b) => b.text).join('\n');

  Json toJson() => {
    'id': id,
    'deck': deck,
    'origin': origin.name,
    if (derivedKind != null) 'derivedKind': derivedKind,
    'topic': topicId,
    if (sectionId != null) 'section': sectionId,
    if (exerciseId != null) 'exercise': exerciseId,
    'order': order,
    'front': [for (final b in front) b.toJson()],
    'back': [for (final b in back) b.toJson()],
  };
}

class ExerciseStep {
  ExerciseStep({
    required this.id,
    required this.title,
    required this.blocks,
    this.frameworkSectionId,
  });
  final String id;
  final String title;
  List<Block> blocks;
  final String? frameworkSectionId;

  Json toJson() => {
    'id': id,
    'title': title,
    if (frameworkSectionId != null) 'framework': frameworkSectionId,
    'blocks': [for (final b in blocks) b.toJson()],
  };
}

class Exercise {
  Exercise({
    required this.id,
    required this.kind,
    required this.title,
    required this.order,
    required this.problem,
    required this.steps,
    required this.sourceUrl,
  });
  final String id;
  final String kind; // system | ood
  final String title;
  final int order;
  List<Block> problem;
  final List<ExerciseStep> steps;
  final String sourceUrl;
  final relatedTopics = <String>{};
  String? coverImage;

  Json toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'order': order,
    if (coverImage != null) 'coverImage': coverImage,
    'relatedTopics': relatedTopics.toList()..sort(),
    'sourceUrl': sourceUrl,
    'problem': [for (final b in problem) b.toJson()],
    'steps': [for (final s in steps) s.toJson()],
  };
}

class QuizQuestion {
  QuizQuestion({
    required this.id,
    required this.topicId,
    required this.kind,
    required this.prompt,
    required this.options,
    required this.answer,
    this.sourceSectionId,
  });
  final String id;
  final String topicId;
  final String kind; // term | numeric
  final List<Block> prompt;
  final List<String> options;
  final int answer;
  final String? sourceSectionId;

  Json toJson() => {
    'id': id,
    'kind': kind,
    'origin': 'derived',
    if (sourceSectionId != null) 'source': sourceSectionId,
    'prompt': [for (final b in prompt) b.toJson()],
    'options': options,
    'answer': answer,
  };
}

class GlossaryEntry {
  GlossaryEntry({
    required this.id,
    required this.term,
    required this.definition,
    required this.sectionId,
  });
  final String id;
  final String term;
  final String definition;
  final String sectionId;
  Json toJson() => {
    'id': id,
    'term': term,
    'definition': definition,
    'section': sectionId,
  };
}

class ImageAsset {
  ImageAsset({
    required this.id,
    required this.sourcePath,
    required this.sourceSha256,
  });
  final String id;
  final String sourcePath;
  final String sourceSha256;
  int width = 0;
  int height = 0;
  String avgColor = '#808080';
  int bytes = 0;
  String encoding = '';

  String get file => 'images/$id.webp';

  Json toJson() => {
    'id': id,
    'file': file,
    'width': width,
    'height': height,
    'avgColor': avgColor,
    'bytes': bytes,
    'encoding': encoding,
    'source': sourcePath,
    'sourceSha256': sourceSha256,
  };
}
