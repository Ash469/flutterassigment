import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user_feedback/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validateName rejects empty or single-char names', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('   '), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Alex'), isNull);
    });

    test('validateEmail rejects invalid emails and accepts valid ones', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('not-an-email'), isNotNull);
      expect(Validators.validateEmail('user@example.com'), isNull);
    });

    test('validateContact rejects short/invalid numbers and accepts valid ones',
        () {
      expect(Validators.validateContact(''), isNotNull);
      expect(Validators.validateContact('123'), isNotNull);
      expect(Validators.validateContact('+1 555 123 4567'), isNull);
    });

    test('validateDescription rejects empty and over-limit descriptions', () {
      expect(Validators.validateDescription(''), isNotNull);
      expect(Validators.validateDescription('   '), isNotNull);
      expect(Validators.validateDescription('Valid bug report'), isNull);
      expect(
        Validators.validateDescription('a' * 5001, maxLength: 5000),
        isNotNull,
      );
    });
  });
}
