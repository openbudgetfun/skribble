/// Turns icon names into the Dart member names of a generated icon class.
library;

/// Words Dart reserves, which can never name a member.
///
/// Built-in identifiers such as `import`, `factory`, and `library` are legal
/// member names, so they stay as they are, as Flutter's `Icons.factory` does.
const _reservedWords = <String>{
  'assert',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'else',
  'enum',
  'extends',
  'false',
  'final',
  'finally',
  'for',
  'if',
  'in',
  'is',
  'new',
  'null',
  'rethrow',
  'return',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'var',
  'void',
  'while',
  'with',
};

/// Instance members every class inherits from `Object`. A static member with
/// one of these names would conflict with it.
const _objectMembers = <String>{
  'hashCode',
  'noSuchMethod',
  'runtimeType',
  'toString',
};

/// Converts an icon [name] such as `arrow-down-0-1` into a lowerCamelCase
/// Dart member name such as `arrowDown0_1`.
///
/// - Hyphens, underscores, dots, and spaces start a new capitalised word.
/// - Two runs of digits stay apart with `_`, so `arrow-down-0-1` and
///   `arrow-down-01` remain different names.
/// - A name that would start with a digit gets a leading `$`
///   (`1password` becomes `$1password`).
/// - A reserved word or an `Object` member gets a trailing `_`
///   (`switch` becomes `switch_`), as in Flutter's `Icons.class_`.
String iconMemberName(String name) {
  final parts = name
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) {
    throw ArgumentError.value(name, 'name', 'has no letters or digits');
  }

  final buffer = StringBuffer(parts.first);

  for (final part in parts.skip(1)) {
    final previous = buffer.toString();
    final joinsDigits =
        _isDigit(previous.codeUnitAt(previous.length - 1)) &&
        _isDigit(part.codeUnitAt(0));
    if (joinsDigits) buffer.write('_');
    buffer.write(part[0].toUpperCase() + part.substring(1));
  }

  var member = buffer.toString();
  if (_isDigit(member.codeUnitAt(0))) member = '\$$member';
  if (_reservedWords.contains(member) || _objectMembers.contains(member)) {
    member = '${member}_';
  }

  return member;
}

/// Maps every name in [names] to its [iconMemberName], in the same order.
///
/// Throws a [StateError] naming the clashing icons when two names would get
/// the same member, so a generator never silently drops an icon.
Map<String, String> iconMemberNames(Iterable<String> names) {
  final members = <String, String>{};
  final owners = <String, String>{};

  for (final name in names) {
    final member = iconMemberName(name);
    final owner = owners[member];
    if (owner != null) {
      throw StateError(
        'Icons "$owner" and "$name" both become the member "$member".',
      );
    }
    owners[member] = name;
    members[name] = member;
  }

  return members;
}

bool _isDigit(int codeUnit) => codeUnit >= 0x30 && codeUnit <= 0x39;
