import 'dart:typed_data';

void saveFile(Uint8List bytes, String fileName) {
  // Non-web platforms do not support browser downloads via html APIs.
  // The app can still show the downloaded byte count.
}
