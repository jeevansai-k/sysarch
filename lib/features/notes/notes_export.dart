import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Where exported notes go. Phones use the share sheet; desktops save a
/// Markdown file where the learner chooses.
abstract class NotesExporter {
  /// Returns a short description of where the notes went, or null if the
  /// learner cancelled.
  Future<String?> export(String markdown);
}

class PlatformNotesExporter implements NotesExporter {
  const PlatformNotesExporter();

  bool get _mobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<String?> export(String markdown) async {
    if (_mobile) {
      final r = await SharePlus.instance.share(
        ShareParams(text: markdown, subject: 'Sysarch notes'),
      );
      return r.status == ShareResultStatus.dismissed ? null : 'Notes shared';
    }
    final location = await getSaveLocation(
      suggestedName: 'sysarch-notes.md',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Markdown', extensions: ['md']),
      ],
    );
    if (location == null) return null;
    await File(location.path).writeAsString(markdown, flush: true);
    return 'Notes saved as ${location.path.split(Platform.pathSeparator).last}';
  }
}

final notesExporterProvider = Provider<NotesExporter>(
  (ref) => const PlatformNotesExporter(),
);
