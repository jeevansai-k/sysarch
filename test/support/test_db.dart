import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sysarch/data/content_import/content_importer.dart';
import 'package:sysarch/data/db/app_database.dart';

import 'file_bundle.dart';

AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// In-memory database with the real bundled content imported.
Future<AppDatabase> importedDb() async {
  final db = memoryDb();
  await ContentImporter(db, bundle: FileAssetBundle()).ensureImported();
  return db;
}
