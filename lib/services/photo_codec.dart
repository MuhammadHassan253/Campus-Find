import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// JPEGs for the campus demo, stored separately from list metadata.
const maxReportPhotoBytes = 750 * 1024;
const maxThumbnailBytes = 24 * 1024;
const preferredReportPhotoBytes = 300 * 1024;
const maxSourcePhotoBytes = 10 * 1024 * 1024;

Uint8List compressReportPhoto(Uint8List input) {
  if (input.isEmpty || input.length > maxSourcePhotoBytes) {
    throw const FormatException('Choose a JPG, PNG or WebP image under 10 MB.');
  }
  img.Image? decoded;
  try { decoded = img.decodeImage(input); } catch (_) {
    throw const FormatException('This photo could not be decoded.');
  }
  if (decoded == null || decoded.width < 1 || decoded.height < 1) {
    throw const FormatException('This photo could not be decoded.');
  }
  final oriented = img.bakeOrientation(decoded);
  // Prefer a smaller file without dropping below 1200 px / quality 68
  // (unless the source itself is smaller). Allow up to 750 KiB for complex photos.
  try {
    return _encodeBounded(oriented, [1600, 1400, 1200], preferredReportPhotoBytes, [82, 74, 68]);
  } on FormatException {
    return _encodeBounded(oriented, [1600, 1400, 1200, 1000, 800, 600, 420, 240], maxReportPhotoBytes, [82, 74, 64, 52]);
  }
}

Uint8List makeReportThumbnail(Uint8List photo) {
  final decoded = img.decodeJpg(photo);
  if (decoded == null) throw const FormatException('Could not prepare a preview of this photo.');
  return _encodeBounded(decoded, [240, 200, 160, 120, 80], maxThumbnailBytes, [72, 60, 48, 36]);
}

Uint8List _encodeBounded(img.Image oriented, List<int> sides, int byteLimit, List<int> qualities) {
  // Rebuild from pixels so original EXIF/GPS metadata is not copied.
  for (final side in sides) {
    final scaled = oriented.width <= side && oriented.height <= side
        ? oriented
        : oriented.width >= oriented.height
            ? img.copyResize(oriented, width: side)
            : img.copyResize(oriented, height: side);
    final rgb = scaled.convert(format: img.Format.uint8, numChannels: 3);
    final pixels = rgb.getBytes(order: img.ChannelOrder.rgb);
    final clean = img.Image.fromBytes(
      width: rgb.width, height: rgb.height, bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes, numChannels: 3,
      order: img.ChannelOrder.rgb,
    );
    for (final quality in qualities) {
      final encoded = img.encodeJpg(clean, quality: quality);
      if (encoded.isNotEmpty && encoded.length <= byteLimit) {
        return encoded;
      }
    }
  }
  throw const FormatException('Could not compress the photo. Choose a smaller image.');
}
