import 'package:skribble_emoji_gen/dart_identifier.dart';
import 'package:test/test.dart';

void main() {
  group('iconMemberName', () {
    test('camel-cases hyphenated and underscored names', () {
      expect(iconMemberName('a-arrow-down'), 'aArrowDown');
      expect(iconMemberName('house'), 'house');
      expect(iconMemberName('logo_github'), 'logoGithub');
      expect(iconMemberName('dot.net'), 'dotNet');
    });

    test('keeps digit runs apart', () {
      expect(iconMemberName('arrow-down-0-1'), 'arrowDown0_1');
      expect(iconMemberName('arrow-down-01'), 'arrowDown01');
      expect(iconMemberName('grid-3x3'), 'grid3x3');
      expect(iconMemberName('heading-1'), 'heading1');
    });

    test('prefixes names that start with a digit', () {
      expect(iconMemberName('1password'), r'$1password');
      expect(iconMemberName('500px-5'), r'$500px5');
    });

    test('suffixes reserved words and Object members', () {
      expect(iconMemberName('switch'), 'switch_');
      expect(iconMemberName('class'), 'class_');
      expect(iconMemberName('hash-code'), 'hashCode_');
    });

    test('leaves built-in identifiers alone', () {
      expect(iconMemberName('import'), 'import');
      expect(iconMemberName('factory'), 'factory');
      expect(iconMemberName('library'), 'library');
    });

    test('rejects a name with no letters or digits', () {
      expect(() => iconMemberName('--'), throwsArgumentError);
    });
  });

  group('iconMemberNames', () {
    test('maps every name in order', () {
      expect(iconMemberNames(['house', 'arrow-up']), {
        'house': 'house',
        'arrow-up': 'arrowUp',
      });
    });

    test('fails on a clash instead of dropping an icon', () {
      expect(
        () => iconMemberNames(['arrow-up', 'arrow_up']),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('arrowUp'),
          ),
        ),
      );
    });
  });
}
