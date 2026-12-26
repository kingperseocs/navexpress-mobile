import 'package:flutter_test/flutter_test.dart';
import 'package:navexpress_mobile/features/scanner/domain/barcode_scan.dart';

// The same cases as the web's barcode-scan.test.ts.
void main() {
  test('accepts real GS1 codes', () {
    for (final code in [
      '7750885004138', // EAN-13, Peru 775 prefix
      '4006381333931', // EAN-13
      '96385074', // EAN-8
      '036000291452', // UPC-A
      '10012345678902', // ITF-14
    ]) {
      expect(hasValidCheckDigit(code), isTrue, reason: code);
    }
  });

  test('rejects a misread digit or an odd length', () {
    for (final code in ['4006381333932', '400638133393', '800436', '40063813339a1', '']) {
      expect(hasValidCheckDigit(code), isFalse, reason: code);
    }
  });

  test("takes the store's own numeric Code 128 labels as they are", () {
    expect(isTrustedCameraRead('4006381333931', isCode128: false), isTrue);
    expect(isTrustedCameraRead('4006381333932', isCode128: false), isFalse);
    expect(isTrustedCameraRead('100234', isCode128: true), isTrue);
    expect(isTrustedCameraRead('AB-12', isCode128: true), isFalse);
  });

  test('a pack held in front counts once; again after it left', () {
    Duration ms(int value) => Duration(milliseconds: value);
    final filter = CameraReadFilter();
    expect(filter.accept('1', ms(0)), isTrue);
    for (var t = 200; t <= 3000; t += 200) {
      expect(filter.accept('1', ms(t)), isFalse);
    }
    expect(filter.accept('2', ms(3050)), isTrue);
    expect(filter.accept('2', ms(3050 + 1501)), isTrue);
  });
}
