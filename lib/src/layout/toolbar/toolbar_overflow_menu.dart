import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/library.dart';

const BorderRadius _kBorderRadius = BorderRadius.all(Radius.circular(5.0));

/// A menu that includes all overflowed toolbar actions.
class ToolbarOverflowMenu extends StatelessWidget {
  /// Builds a menu that includes all overflowed toolbar actions and appears
  /// as a popup below the [ToolbarOverflowButton].
  ///
  /// Has a similar styling to a pulldown menu.
  const ToolbarOverflowMenu({
    super.key,
    required this.children,
    this.spacious = false,
  });

  /// The list of children widgets to lay out vertically inside the menu.
  final List<Widget> children;

  /// The larger popover used by the persistent More button and its submenus.
  final bool spacious;

  /// Shared icon size for toolbar menu rows.
  static const double iconSize = 18;

  /// Shared text size for toolbar menu rows.
  static const double fontSize = 13;

  /// Minimum height of a toolbar action row.
  static const double itemHeight = 36;

  /// Space between a menu icon and its label.
  static const double iconSpacing = 12;

  static bool isSpacious(BuildContext context) =>
      context.findAncestorWidgetOfExactType<ToolbarOverflowMenu>()?.spacious ??
      false;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.all(spacious ? 8 : 6),
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
    final dark = MacosTheme.brightnessOf(context).isDark;
    final decoration = BoxDecoration(
      color: dark
          ? MacosColors.darkToolbarMenuBackground
          : const Color(0xfffdfdfe),
      borderRadius: spacious ? BorderRadius.circular(11) : _kBorderRadius,
      border: Border.all(
        width: 0.5,
        color: dark
            ? MacosColors.darkToolbarMenuBorder
            : const Color(0xffd5d5da),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? .28 : .12),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: spacious
          ? Container(width: 224, decoration: decoration, child: content)
          : IntrinsicWidth(
              child: dark
                  ? Container(decoration: decoration, child: content)
                  : MacosOverlayFilter(
                      color: MacosPulldownButtonTheme.of(
                        context,
                      ).pulldownColor?.withValues(alpha: 0.25),
                      borderRadius: _kBorderRadius,
                      child: content,
                    ),
            ),
    );
  }
}
