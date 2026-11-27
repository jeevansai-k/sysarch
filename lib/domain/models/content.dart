import 'package:flutter/foundation.dart';

import 'blocks.dart';

enum SectionKind {
  lesson,
  tradeoffs,
  furtherReading;

  static SectionKind parse(String s) => switch (s) {
    'tradeoffs' => SectionKind.tradeoffs,
    'furtherReading' => SectionKind.furtherReading,
    _ => SectionKind.lesson,
  };
}

@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.isCore,
    required this.order,
  });
  final String id;
  final String title;
  final String icon;
  final String tint;
  final bool isCore;
  final int order;
}

@immutable
class TopicSummary {
  const TopicSummary({
    required this.id,
    required this.trackId,
    required this.title,
    required this.summary,
    required this.isCore,
    required this.order,
    required this.estMinutes,
    required this.sectionCount,
  });
  final String id;
  final String trackId;
  final String title;
  final String summary;
  final bool isCore;
  final int order;
  final int estMinutes;
  final int sectionCount;
}

@immutable
class Section {
  const Section({
    required this.id,
    required this.topicId,
    required this.title,
    required this.level,
    required this.kind,
    required this.words,
    required this.blocks,
    this.parentId,
  });
  final String id;
  final String topicId;
  final String title;

  /// 0 = overview, 1 = top-level section, 2+ = nested.
  final int level;
  final SectionKind kind;
  final int words;
  final String? parentId;
  final List<ContentBlock> blocks;

  /// Whether this section counts towards lesson progress (plan.md §8.2).
  bool get countsForProgress => kind != SectionKind.furtherReading && words > 0;
}

@immutable
class TopicDetail {
  const TopicDetail({
    required this.summary,
    required this.track,
    required this.sections,
    required this.sourceUrl,
  });
  final TopicSummary summary;
  final Track track;
  final List<Section> sections;
  final String sourceUrl;

  String get id => summary.id;
  String get title => summary.title;
}

@immutable
class ImageMeta {
  const ImageMeta({
    required this.id,
    required this.file,
    required this.width,
    required this.height,
    required this.avgColor,
  });
  final String id;
  final String file;
  final int width;
  final int height;

  /// 0xAARRGGBB.
  final int avgColor;

  String get assetPath => 'assets/content/$file';
  double get aspectRatio => height == 0 ? 4 / 3 : width / height;
}

@immutable
class ContentInfo {
  const ContentInfo({
    required this.contentVersion,
    required this.upstreamCommit,
    required this.upstreamDate,
  });
  final String contentVersion;
  final String upstreamCommit;
  final String upstreamDate;
}

int parseHexColor(String hex) {
  final h = hex.replaceFirst('#', '');
  return 0xFF000000 | int.parse(h.length == 6 ? h : '808080', radix: 16);
}
