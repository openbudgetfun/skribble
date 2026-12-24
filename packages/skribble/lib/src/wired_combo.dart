import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' show DropdownMenuItem;
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'generated/skribble_glyphs.g.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_menu_sheet.dart';
import 'wired_theme.dart';

/// A hand-drawn dropdown selector with a padded label and a pen chevron.
///
/// A tap opens the choices on a sheet of paper under the field, with the
/// current one swiped with the marker. Give it a [hint] to show while nothing
/// is picked.
///
/// See also:
///  * `WiredDropdownMenu`, for an M3-style dropdown menu.
class WiredCombo<T> extends HookWidget {
  /// The selected value, or null for an empty field.
  final T? value;

  /// Shown in the field while [value] is null, such as "Choose one…".
  final String? hint;

  /// Available menu rows, including their enabled state and tap callbacks.
  final List<DropdownMenuItem<T>> items;

  /// Return true when the caller owns [value] and rebuilds it.
  /// Return false or null to update selection internally.
  final bool? Function(T?)? onChanged;

  /// Creates a selector from dropdown menu items.
  const WiredCombo({
    super.key,
    required this.items,
    this.value,
    this.hint,
    this.onChanged,
  });

  /// Creates a selector from unique values and their visible labels.
  /// Return true from [onChanged] when the caller owns [value] and rebuilds it.
  /// Return false or null, or omit the callback, to update selection internally.
  factory WiredCombo.options({
    Key? key,
    required Map<T, Widget> options,
    T? value,
    String? hint,
    bool? Function(T?)? onChanged,
  }) => WiredCombo<T>(
    key: key,
    value: value,
    hint: hint,
    onChanged: onChanged,
    items: [
      for (final option in options.entries)
        DropdownMenuItem(value: option.key, child: option.value),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final internalValue = useState<T?>(value);
    final open = useState(false);
    // Reserve a scaled 24px label line plus vertical breathing room.
    final height = math.max(
      // As tall as a WiredInput, and a full touch target.
      48.0,
      MediaQuery.textScalerOf(context).scale(24) + 24,
    );

    useEffect(() {
      internalValue.value = value;
      return null;
    }, [value]);

    final current = items
        .where((item) => item.value == internalValue.value)
        .firstOrNull;

    Future<void> show() async {
      final field = context.findRenderObject() as RenderBox?;
      if (field == null || !field.hasSize) return;
      open.value = true;
      final picked = await showWiredMenu<DropdownMenuItem<T>>(
        context: context,
        semanticLabel: 'Choices',
        width: field.size.width,
        rows: (context) => [
          for (final (index, item) in items.indexed)
            WiredMenuRow(
              picked: item == current,
              enabled: item.enabled,
              autofocus: current == null ? index == 0 : item == current,
              onActivate: () => Navigator.of(context).pop(item),
              child: _label(item),
            ),
        ],
      );
      if (!context.mounted) return;
      open.value = false;
      if (picked == null) return;
      picked.onTap?.call();
      final isControlled = onChanged?.call(picked.value) ?? false;
      if (!isControlled) internalValue.value = picked.value;
    }

    return buildWiredElement(
      child: Semantics(
        container: true,
        button: true,
        enabled: items.isNotEmpty,
        expanded: open.value,
        child: WiredActivatable(
          onActivate: items.isEmpty ? null : () => unawaited(show()),
          ringRadius: kSkribbleRadiusInput,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: _border(theme, open: open.value)),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultTextStyle.merge(
                            style: TextStyle(
                              fontSize: 16,
                              color: current == null
                                  ? theme.disabledTextColor
                                  : theme.textColor,
                            ),
                            child: switch (current) {
                              null => Text(
                                hint ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              final item => _label(item),
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Transform.flip(
                          flipY: open.value,
                          child: WiredSvgIcon(
                            data: SkribbleGlyphs.chevronDown,
                            size: wiredIconSize(context, 24),
                            color: items.isEmpty
                                ? theme.disabledTextColor
                                : theme.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(DropdownMenuItem<T> item) => DefaultTextStyle.merge(
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    child: Align(alignment: item.alignment, child: item.child),
  );

  Widget _border(WiredThemeData theme, {required bool open}) => IgnorePointer(
    child: WiredCanvas(
      washColor: items.isEmpty ? null : theme.pressedColor(),
      painter: WiredRoundedRectangleBase(
        borderRadius: const BorderRadius.all(
          Radius.circular(kSkribbleRadiusInput),
        ),
        // The open field takes the full pen, as a focused one does.
        strokeWidth: open ? theme.strokeWidth : theme.controlStrokeWidth,
        fillColor: theme.fillColor,
        borderColor: items.isEmpty
            ? theme.disabledBorderColor
            : open
            ? theme.borderColor
            : theme.controlBorderColor,
      ),
      // With nothing to choose from it has no paper of its own, like a field
      // that is switched off.
      fillerType: items.isEmpty
          ? RoughFilter.noFiller
          : RoughFilter.solidFiller,
    ),
  );
}
