import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/utils/clock.dart';

/// Lets the owner pick a photo of a cheque and keeps a copy inside the app's
/// own folder, so it survives even if the original is deleted. Photos stay on
/// this phone and are not part of the backup.
Future<String?> pickAndStoreChequePhoto() async {
  final files = await FilePicker.pickFiles(type: FileType.image);
  if (files.isEmpty) return null;
  final picked = files.first;
  final bytes = await picked.readAsBytes();
  final dir = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'cheque_photos'));
  await dir.create(recursive: true);
  final ext = p.extension(picked.name).isEmpty ? '.jpg' : p.extension(picked.name);
  final file = File(p.join(dir.path, '${const IdGenerator().newId()}$ext'));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
