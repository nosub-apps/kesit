import 'dart:typed_data';

/// Kullanıcının seçtiği dosya. Baytlar boyut kontrolünden sonra okunur.
class PickedFile {
  const PickedFile({
    required this.name,
    required this.sizeInBytes,
    required this.readBytes,
  });

  final String name;
  final int sizeInBytes;
  final Future<Uint8List> Function() readBytes;
}
