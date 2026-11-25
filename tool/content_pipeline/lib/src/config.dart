import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

class TopicConfig {
  TopicConfig({required this.anchor, this.id, this.title});
  final String anchor;
  final String? id;
  final String? title;
}

class TrackConfig {
  TrackConfig({
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.core,
    required this.topics,
  });
  final String id;
  final String title;
  final String icon;
  final String tint;
  final bool core;
  final List<TopicConfig> topics;
}

class TopicMapConfig {
  TopicMapConfig({
    required this.tracks,
    required this.ignoredHeadings,
    required this.anchorRedirects,
  });
  final List<TrackConfig> tracks;
  final Set<String> ignoredHeadings;
  final Map<String, String> anchorRedirects;
}

class ExerciseConfig {
  ExerciseConfig({
    required this.id,
    required this.kind,
    required this.dir,
    this.readmeAnchor,
    this.notebook,
    this.code,
  });
  final String id;
  final String kind;
  final String dir;
  final String? readmeAnchor;
  final String? notebook;
  final String? code;
}

class ImageMapConfig {
  ImageMapConfig({required this.imgur, required this.unavailable});
  final Map<String, String> imgur;
  final Set<String> unavailable;
}

class LockConfig {
  LockConfig({
    required this.repo,
    required this.commit,
    required this.commitDate,
    required this.locale,
  });
  final String repo;
  final String commit;
  final String commitDate;
  final String locale;

  String get webBase {
    final r = repo.replaceAll(RegExp(r'\.git$'), '');
    return r;
  }

  String blobUrl(String path) => '$webBase/blob/$commit/$path';
  String get readmeUrl => blobUrl('README.md');
}

/// All configuration files under `config/`.
class PipelineConfig {
  PipelineConfig({
    required this.lock,
    required this.topicMap,
    required this.exercises,
    required this.images,
    required this.cardOverrides,
    required this.idAliases,
    required this.derivedExclude,
  });

  final LockConfig lock;
  final TopicMapConfig topicMap;
  final List<ExerciseConfig> exercises;
  final ImageMapConfig images;
  final Map<String, Map<String, String>> cardOverrides;
  final Map<String, String?> idAliases;

  /// Derived card/quiz/glossary IDs pruned after review (decision D1).
  final Set<String> derivedExclude;

  static PipelineConfig load(String dir) {
    Object? y(String f) => loadYaml(File(p.join(dir, f)).readAsStringSync());
    final lockJson =
        jsonDecode(File(p.join(dir, 'content.lock.json')).readAsStringSync())
            as Map;
    final topicMap = y('topic_map.yaml') as YamlMap;
    final ex = y('exercises.yaml') as YamlMap;
    final img = y('image_map.yaml') as YamlMap;
    final cards = (y('card_overrides.yaml') as YamlMap?)?['cards'] as YamlMap?;
    final aliases = (y('id_aliases.yaml') as YamlMap?)?['aliases'] as YamlMap?;
    final exclude =
        (y('derived_exclude.yaml') as YamlMap?)?['exclude'] as YamlList?;

    return PipelineConfig(
      lock: LockConfig(
        repo: lockJson['upstreamRepo'] as String,
        commit: lockJson['upstreamCommit'] as String,
        commitDate: lockJson['upstreamCommitDate'] as String,
        locale: lockJson['locale'] as String,
      ),
      topicMap: TopicMapConfig(
        tracks: [
          for (final t in topicMap['tracks'] as YamlList)
            TrackConfig(
              id: t['id'] as String,
              title: t['title'] as String,
              icon: t['icon'] as String,
              tint: t['tint'] as String,
              core: t['core'] as bool,
              topics: [
                for (final tp in t['topics'] as YamlList)
                  TopicConfig(
                    anchor: tp['anchor'] as String,
                    id: tp['id'] as String?,
                    title: tp['title'] as String?,
                  ),
              ],
            ),
        ],
        ignoredHeadings: {
          ...(topicMap['ignored_headings'] as YamlList).cast<String>(),
        },
        anchorRedirects: {
          for (final e
              in ((topicMap['anchor_redirects'] as YamlMap?) ?? YamlMap())
                  .entries)
            e.key as String: e.value as String,
        },
      ),
      exercises: [
        for (final kind in ['system', 'ood'])
          for (final e in (ex[kind] as YamlList))
            ExerciseConfig(
              id: e['id'] as String,
              kind: kind,
              dir: e['dir'] as String,
              readmeAnchor: e['readme_anchor'] as String?,
              notebook: e['notebook'] as String?,
              code: e['code'] as String?,
            ),
      ],
      images: ImageMapConfig(
        imgur: {
          for (final e in (img['imgur'] as YamlMap).entries)
            '${e.key}': e.value as String,
        },
        unavailable: {
          ...((img['unavailable'] as YamlList?) ?? YamlList()).map((e) => '$e'),
        },
      ),
      cardOverrides: {
        for (final e in (cards ?? YamlMap()).entries)
          e.key as String: {
            for (final f in (e.value as YamlMap).entries)
              f.key as String: '${f.value}',
          },
      },
      idAliases: {
        for (final e in (aliases ?? YamlMap()).entries)
          e.key as String: e.value as String?,
      },
      derivedExclude: {...?exclude?.map((e) => '$e')},
    );
  }
}
