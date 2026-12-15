import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/validation/validators.dart';

void main() {
  group('isValidOneTimeCode', () {
    test('accepts exactly six digits', () {
      expect(isValidOneTimeCode('123456'), isTrue);
      expect(isValidOneTimeCode('000000'), isTrue);
    });

    test('rejects other lengths and characters', () {
      expect(isValidOneTimeCode(''), isFalse);
      expect(isValidOneTimeCode('12345'), isFalse);
      expect(isValidOneTimeCode('1234567'), isFalse);
      expect(isValidOneTimeCode('12a456'), isFalse);
      expect(isValidOneTimeCode('123 56'), isFalse);
    });
  });

  group('validateDocumentFile', () {
    test('accepts allowed types under the limit', () {
      for (final name in ['id.jpg', 'id.JPEG', 'id.png', 'scan.pdf']) {
        expect(
          validateDocumentFile(fileName: name, sizeBytes: 1024),
          isNull,
          reason: name,
        );
      }
    });

    test('accepts a file of exactly 5 MB', () {
      expect(
        validateDocumentFile(fileName: 'id.jpg', sizeBytes: maxDocumentBytes),
        isNull,
      );
    });

    test('rejects anything over 5 MB', () {
      expect(
        validateDocumentFile(
          fileName: 'id.jpg',
          sizeBytes: maxDocumentBytes + 1,
        ),
        'That file is over 5 MB. Choose a smaller one.',
      );
    });

    test('rejects other file types', () {
      expect(
        validateDocumentFile(fileName: 'id.heic', sizeBytes: 1024),
        'Choose a JPG, PNG or PDF file.',
      );
      expect(
        validateDocumentFile(fileName: 'noextension', sizeBytes: 1024),
        'Choose a JPG, PNG or PDF file.',
      );
    });

    test('rejects an empty file', () {
      expect(
        validateDocumentFile(fileName: 'id.png', sizeBytes: 0),
        'That file is empty.',
      );
    });
  });
}
