import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:campusfind/services/photo_codec.dart';

void main() {
  test('compresses a valid photo to bounded JPEG bytes', () {
    final source = img.Image(width: 1000, height: 800);
    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        source.setPixelRgb(x, y, (x * 17 + y * 7) % 256, (x * 3 + y * 11) % 256, (x + y * 43) % 256);
      }
    }
    final photo = compressReportPhoto(img.encodePng(source));
    expect(photo.length, lessThanOrEqualTo(maxReportPhotoBytes));
    expect(photo[0], 0xff);
    expect(photo[1], 0xd8);
    final decoded = img.decodeJpg(photo)!;
    expect(decoded.width, lessThanOrEqualTo(1600));
    expect(decoded.height, lessThanOrEqualTo(1600));
    final thumbnail = makeReportThumbnail(photo);
    expect(thumbnail.length, lessThanOrEqualTo(maxThumbnailBytes));
    final preview = img.decodeJpg(thumbnail)!;
    expect(preview.width, lessThanOrEqualTo(240));
    expect(preview.height, lessThanOrEqualTo(240));
  });
  test('rejects invalid image bytes', () {
    expect(() => compressReportPhoto(Uint8List.fromList([1, 2, 3])), throwsFormatException);
  });
}
