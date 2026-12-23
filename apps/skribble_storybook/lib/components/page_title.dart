import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// A storybook page's name, in its app bar. On a wide page it stands a step
/// over the names on the cards below.
class PageTitle extends HookWidget {
  /// Creates a page's name.
  const PageTitle(this.name, {super.key});

  /// What the page is called.
  final String name;

  @override
  Widget build(BuildContext context) => Text(
    name,
    style: MediaQuery.sizeOf(context).width >= 768
        ? const TextStyle(fontSize: 24)
        : null,
  );
}
