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
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: spacious
          ? Container(
              width: 224,
              decoration: BoxDecoration(
                color: dark ? const Color(0xff303033) : const Color(0xfffdfdfe),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  width: 0.5,
                  color: dark
                      ? const Color(0xff545459)
                      : const Color(0xffd5d5da),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? .28 : .12),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: content,
            )
          : IntrinsicWidth(
              child: MacosOverlayFilter(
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
