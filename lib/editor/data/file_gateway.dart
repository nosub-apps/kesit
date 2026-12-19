import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../domain/picked_file.dart';

/// Sistem dosya pencereleri. Kaydetme her zaman kullanıcının seçtiği yeni bir konuma yapılır.
class FileGateway {
  Future<List<PickedFile>> pickPdfs(String dialogTitle) async {
    final files = await FilePicker.pickFiles(
      dialogTitle: dialogTitle,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    return [
      for (final f in files)
        PickedFile(
          name: f.name,
          sizeInBytes: await f.xFile.length(),
          readBytes: f.xFile.readAsBytes,
        ),
    ];
  }

  /// Kullanıcı vazgeçerse false döner.
  Future<bool> savePdf({
    required String dialogTitle,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final uri = await FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/pdf',
    );
    return uri != null;
  }
}
