// The web's camera rules (src/domain/services/barcode-scan.ts).

/// Readers may add spaces depending on their setup.
String normalizeScannedCode(String raw) => raw.replaceAll(RegExp(r'\s+'), '');

/// GS1 check digit of EAN-8, UPC-A (12), EAN-13 and ITF-14: weights 3,1,3…
/// from the right, excluding the check digit itself. A camera can misread a
/// bar; a wrong check digit means the read is not trusted.
bool hasValidCheckDigit(String code) {
  if (!RegExp(r'^(\d{8}|\d{12,14})$').hasMatch(code)) return false;
  final digits = [for (final char in code.split('')) int.parse(char)];
  final check = digits.removeLast();
  var sum = 0;
  for (final (i, digit) in digits.reversed.indexed) {
    sum += digit * (i.isEven ? 3 : 1);
  }
  return (10 - sum % 10) % 10 == check;
}

/// Codes the camera may hand over: GS1 codes with a valid check digit, or
/// the store's own short labels (Code 128, 6+ digits, no check digit).
bool isTrustedCameraRead(String code, {required bool isCode128}) =>
    isCode128 ? RegExp(r'^\d{6,14}$').hasMatch(code) : hasValidCheckDigit(code);

/// The camera sees the same pack several times a second. A different code
/// always counts; the same one only after [pause] without seeing it, so
/// holding it in front is one scan.
class CameraReadFilter {
  static const pause = Duration(milliseconds: 1500);

  String? _code;
  Duration _seenAt = Duration.zero;

  /// Whether this sighting is a new scan. [now] comes from a running clock.
  bool accept(String code, Duration now) {
    final held = _code == code && now - _seenAt < pause;
    _code = code;
    _seenAt = now;
    return !held;
  }
}
