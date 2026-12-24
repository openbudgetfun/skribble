import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons/skribble_icons.dart';

/// Searches every bundled icon set through one lookup.
void main() {
  // Lets WiredIcon(icon: Icons.search) draw hand-drawn Material geometry.
  registerSkribbleIcons();
  runApp(
    SkribbleApp(
      title: 'Find an icon',
      wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
      darkWiredTheme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      ),
      // Text fields still need Material's theme and translations above them.
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: const IconsExample(),
    ),
  );
}

/// A search field over a grid of matching icons.
class IconsExample extends StatefulWidget {
  /// Creates the example screen.
  const IconsExample({super.key});

  @override
  State<IconsExample> createState() => _IconsExampleState();
}

class _IconsExampleState extends State<IconsExample> {
  final _query = TextEditingController(text: 'sun');
  late final List<String> _names = skribbleIconIdentifiers.toSet().toList();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final query = _query.text.trim().toLowerCase();
    // `sun` finds names with that word, such as `cloud-sun`, and after them
    // names with a word that starts with it, such as `sunset`.
    final start = '(^|-)${RegExp.escape(query)}';
    final found = {
      ..._names.where(RegExp('$start(-|\$)').hasMatch),
      ..._names.where(RegExp(start).hasMatch),
    }.take(60).toList();

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('Find an icon')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: WiredInput(
              controller: _query,
              labelText: 'Search ${_names.length} icons',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 148,
                mainAxisExtent: 128,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: found.length,
              itemBuilder: (context, i) => WiredCard(
                color: theme.accentAt(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    // Icons follow the ambient colour, or take one of their own.
                    WiredSvgIcon(
                      data: lookupSkribbleIconByIdentifier(found[i])!,
                      size: 48,
                    ),
                    Text(
                      // Long names break after a hyphen.
                      found[i].replaceAll('-', '-\u200b'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
