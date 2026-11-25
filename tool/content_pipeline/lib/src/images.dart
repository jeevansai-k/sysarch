import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'config.dart';
import 'model.dart';
import 'slug.dart';

/// Resolves image references to repo files, dedupes them by content hash,
/// and encodes them to WebP with `cwebp` (plan.md §6.1 step 6).
class ImageRegistry {
  ImageRegistry({
    required this.repoRoot,
    required this.config,
    required this.warn,
  });

  final String repoRoot;
  final ImageMapConfig config;
  final void Function(String) warn;

  /// Repo-relative source path → origin of first reference (for reporting).
  final referenced = <String, String>{};

  /// (origin, src) of images that are not available offline.
  final missing = <(String, String)>[];

  /// Final assets, and path → asset id, after [finalize].
  final assets = <ImageAsset>[];
  final idForPath = <String, String>{};

  static const maxWidth = 2048;

  /// Returns a repo-relative path for [src], or null if not available.
  String? resolve(
    String src, {
    required String baseDir,
    required String origin,
  }) {
    final clean = src.trim();
    if (clean.isEmpty) return null;
    final uri = Uri.tryParse(clean);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      // GitHub's camo proxy hex-encodes the original URL in its last segment.
      if (uri.host == 'camo.githubusercontent.com' &&
          uri.pathSegments.length >= 2) {
        final decoded = decodeCamo(uri.pathSegments.last);
        if (decoded != null) {
          return resolve(decoded, baseDir: baseDir, origin: origin);
        }
      }
      if (config.unavailable.contains(clean)) {
        missing.add((origin, clean));
        return null;
      }
      if (uri.host.endsWith('imgur.com')) {
        final id = p.basenameWithoutExtension(uri.path);
        final mapped = config.imgur[id];
        if (mapped != null) return _found(mapped, origin);
        for (final ext in ['png', 'jpg', 'jpeg', 'gif']) {
          final local = 'images/$id.$ext';
          if (File(p.join(repoRoot, local)).existsSync()) {
            return _found(local, origin);
          }
        }
        if (!config.unavailable.contains(id)) {
          warn(
            'Unmapped imgur image $clean (in $origin) — add it to image_map.yaml',
          );
        }
        missing.add((origin, clean));
        return null;
      }
      warn(
        'Remote image $clean (in $origin) is not mapped — shown as caption only',
      );
      missing.add((origin, clean));
      return null;
    }
    final rel = p.posix.normalize(p.posix.join(baseDir, uri?.path ?? clean));
    if (File(p.join(repoRoot, rel)).existsSync()) return _found(rel, origin);
    warn('Image $clean (in $origin) not found at $rel');
    missing.add((origin, clean));
    return null;
  }

  String _found(String rel, String origin) {
    if (!File(p.join(repoRoot, rel)).existsSync()) {
      warn('image_map.yaml points to missing file $rel');
    }
    referenced.putIfAbsent(rel, () => origin);
    return rel;
  }

  /// Dedupes by SHA-256 and assigns stable IDs. The canonical file of a
  /// duplicate group is its lexicographically smallest path, so IDs do not
  /// depend on the order images were encountered.
  void finalize() {
    final bySha = <String, List<String>>{};
    for (final rel in referenced.keys) {
      final bytes = File(p.join(repoRoot, rel)).readAsBytesSync();
      bySha.putIfAbsent(sha256.convert(bytes).toString(), () => []).add(rel);
    }
    final used = <String>{};
    final groups = bySha.entries.toList()
      ..sort(
        (a, b) => (a.value..sort()).first.compareTo((b.value..sort()).first),
      );
    for (final g in groups) {
      final canonical = g.value.first;
      var id = idSlug(p.basenameWithoutExtension(canonical));
      if (used.contains(id)) {
        var n = 2;
        while (used.contains('$id-$n')) {
          n++;
        }
        id = '$id-$n';
      }
      used.add(id);
      assets.add(
        ImageAsset(id: id, sourcePath: canonical, sourceSha256: g.key),
      );
      for (final path in g.value) {
        idForPath[path] = id;
      }
    }
    assets.sort((a, b) => a.id.compareTo(b.id));
  }

  /// Encodes every asset into [outDir]/images. Reuses previous results whose
  /// source hash is unchanged (from [previous] images.json) unless [force].
  Future<void> encodeAll({
    required String outDir,
    required Map<String, Map<String, Object?>> previous,
    required bool force,
    required bool checkOnly,
    required void Function(String) error,
  }) async {
    final imagesDir = Directory(p.join(outDir, 'images'))
      ..createSync(recursive: true);
    final pending = <ImageAsset>[];
    for (final a in assets) {
      final prev = previous[a.id];
      final file = File(p.join(outDir, a.file));
      if (!force &&
          prev != null &&
          prev['sourceSha256'] == a.sourceSha256 &&
          file.existsSync()) {
        a
          ..width = prev['width'] as int
          ..height = prev['height'] as int
          ..avgColor = prev['avgColor'] as String
          ..bytes = prev['bytes'] as int
          ..encoding = prev['encoding'] as String;
      } else if (checkOnly) {
        error(
          'Image ${a.id} (${a.sourcePath}) changed or is missing — run the pipeline',
        );
      } else {
        pending.add(a);
      }
    }
    if (pending.isEmpty) return;
    final tmp = Directory.systemTemp.createTempSync('sysarch_img_');
    try {
      final batch = Platform.numberOfProcessors.clamp(1, 8);
      for (var i = 0; i < pending.length; i += batch) {
        await Future.wait([
          for (final a in pending.skip(i).take(batch))
            _encode(a, imagesDir.path, tmp.path),
        ]);
      }
    } finally {
      tmp.deleteSync(recursive: true);
    }
  }

  Future<void> _encode(ImageAsset a, String imagesDir, String tmp) async {
    final src = p.join(repoRoot, a.sourcePath);
    final (w, _) = readImageSize(File(src).readAsBytesSync());
    final resize = w > maxWidth ? ['-resize', '$maxWidth', '0'] : <String>[];
    final lossless = p.join(tmp, '${a.id}.ll.webp');
    final lossy = p.join(tmp, '${a.id}.q90.webp');
    await _run('cwebp', [
      '-quiet',
      '-metadata',
      'none',
      '-lossless',
      '-z',
      '6',
      ...resize,
      src,
      '-o',
      lossless,
    ]);
    await _run('cwebp', [
      '-quiet',
      '-metadata',
      'none',
      '-q',
      '90',
      '-m',
      '6',
      '-sharp_yuv',
      ...resize,
      src,
      '-o',
      lossy,
    ]);
    final llSize = File(lossless).lengthSync();
    final lySize = File(lossy).lengthSync();
    final pick = llSize <= lySize ? lossless : lossy;
    a.encoding = llSize <= lySize ? 'lossless' : 'lossy-q90';
    final out = p.join(imagesDir, '${a.id}.webp');
    File(pick).copySync(out);
    a.bytes = File(out).lengthSync();
    final info = await _run('webpinfo', [out]);
    a.width = int.parse(RegExp(r'Width:\s*(\d+)').firstMatch(info)!.group(1)!);
    a.height = int.parse(
      RegExp(r'Height:\s*(\d+)').firstMatch(info)!.group(1)!,
    );
    final ppm = p.join(tmp, '${a.id}.ppm');
    await _run('dwebp', ['-quiet', out, '-ppm', '-o', ppm]);
    a.avgColor = averageColorFromPpm(File(ppm).readAsBytesSync());
  }

  static Future<String> _run(String exe, List<String> args) async {
    final r = await Process.run(exe, args);
    if (r.exitCode != 0) {
      throw ProcessException(exe, args, '${r.stderr}', r.exitCode);
    }
    return '${r.stdout}';
  }

  /// Version string of cwebp (recorded in the report, not the manifest).
  static Future<String> cwebpVersion() async {
    try {
      final r = await Process.run('cwebp', ['-version']);
      return '${r.stdout}'.split('\n').first.trim();
    } on ProcessException {
      return 'not installed';
    }
  }
}

/// Decodes a camo hex segment back to the original URL (or null).
String? decodeCamo(String hex) {
  if (hex.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) return null;
  final bytes = [
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];
  final s = utf8.decode(bytes, allowMalformed: true);
  return s.startsWith('http') ? s : null;
}

/// Width/height from PNG or JPEG headers.
(int, int) readImageSize(Uint8List b) {
  if (b.length > 24 && b[0] == 0x89 && b[1] == 0x50) {
    final d = ByteData.sublistView(b);
    return (d.getUint32(16), d.getUint32(20));
  }
  if (b.length > 4 && b[0] == 0xFF && b[1] == 0xD8) {
    var i = 2;
    while (i + 9 < b.length) {
      if (b[i] != 0xFF) {
        i++;
        continue;
      }
      final marker = b[i + 1];
      final len = (b[i + 2] << 8) | b[i + 3];
      if (marker >= 0xC0 &&
          marker <= 0xCF &&
          marker != 0xC4 &&
          marker != 0xC8 &&
          marker != 0xCC) {
        final h = (b[i + 5] << 8) | b[i + 6];
        final w = (b[i + 7] << 8) | b[i + 8];
        return (w, h);
      }
      i += 2 + len;
    }
  }
  return (0, 0);
}

/// Average sRGB colour of a binary PPM (P6) image as `#RRGGBB`.
String averageColorFromPpm(Uint8List b) {
  // Header: "P6\n<w> <h>\n<max>\n" (whitespace-separated, may contain comments).
  var i = 0;
  final fields = <String>[];
  while (fields.length < 4 && i < b.length) {
    while (i < b.length && _isSpace(b[i])) {
      i++;
    }
    if (b[i] == 0x23) {
      while (i < b.length && b[i] != 0x0A) {
        i++;
      }
      continue;
    }
    final start = i;
    while (i < b.length && !_isSpace(b[i])) {
      i++;
    }
    fields.add(ascii.decode(b.sublist(start, i)));
  }
  i++; // single whitespace after maxval
  final w = int.parse(fields[1]);
  final h = int.parse(fields[2]);
  var r = 0, g = 0, bl = 0;
  final n = w * h;
  for (var px = 0; px < n; px++) {
    final o = i + px * 3;
    r += b[o];
    g += b[o + 1];
    bl += b[o + 2];
  }
  String hex(int v) => (v ~/ n).toRadixString(16).padLeft(2, '0');
  return '#${hex(r)}${hex(g)}${hex(bl)}'.toUpperCase();
}

bool _isSpace(int c) => c == 0x20 || c == 0x0A || c == 0x0D || c == 0x09;
