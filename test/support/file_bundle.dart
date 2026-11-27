import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Serves project files as assets (tests read the real bundled content).
class FileAssetBundle extends CachingAssetBundle {
  FileAssetBundle([this.root = '.']);
  final String root;

  @override
  Future<ByteData> load(String key) async {
    final bytes = await File('$root/$key').readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode(await File('$root/$key').readAsBytes());
}
