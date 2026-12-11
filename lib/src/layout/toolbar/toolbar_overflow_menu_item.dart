import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/library.dart';

/// A menu-item that belongs in the toolbar overflowed actions menu.
class ToolbarOverflowMenuItem extends StatefulWidget {
  /// Builds a menu-item that belongs in the toolbar overflowed actions menu.
  const ToolbarOverflowMenuItem({
    super.key,
    this.onPressed,
    required this.label,
    this.leading,
    this.shortcutLabel,
    this.subMenuItems,
    this.isSelected,
  });

  /// The callback that is called when the menu item is tapped or otherwise
  /// activated.
  ///
  /// If this is set to null, the menu item will be disabled (greyed out).
  final VoidCallback? onPressed;

  /// The label to show as the menu item's content.
  ///
  /// Must be non-null.
  final String label;

  /// An optional glyph to show before the label.
  final Widget? leading;

  /// The active keyboard binding displayed at the trailing edge.
  final String? shortcutLabel;

  /// An optional list of menu items to show in a submenu. This submenu will
  /// be opened at the left side, when the mouse hovers over this menu item.
  ///
  /// Used when a toolbar pulldown button is included in the toolbar overflowed actions menu.
  final List<ToolbarOverflowMenuItem>? subMenuItems;

  /// If this menu item is currently selected, i.e. its submenu is open.
  ///
  /// Used when a toolbar pulldown button is included in the toolbar overflowed actions menu.
  final bool? isSelected;

  @override
  State<ToolbarOverflowMenuItem> createState() =>
      _ToolbarOverflowMenuItemState();
}

class _ToolbarOverflowMenuItemState extends State<ToolbarOverflowMenuItem> {
  bool _isHovered = false;
  bool _isFocused = false;

  void _handleFocusChange(bool focused) {
    setState(() => _isFocused = focused);
  }

  void _handleOnTap() {
    if (widget.subMenuItems?.isNotEmpty != true) {
      Navigator.pop(context);
    }
    widget.onPressed?.call();
  }

  bool get _isHighlighted =>
      _isHovered || _isFocused || widget.isSelected == true;

  Color get _textColor => _isHighlighted
      ? MacosColors.white
      : MacosTheme.brightnessOf(
          context,
        ).resolve(MacosColors.black, MacosColors.white);

  @override
  Widget build(BuildContext context) {
    final MacosThemeData theme = MacosTheme.of(context);
    final hasSubMenu =
        widget.subMenuItems != null && widget.subMenuItems!.isNotEmpty;

    final enabled = widget.onPressed != null;
    final spacious = ToolbarOverflowMenu.isSpacious(context);
    final dark = theme.brightness.isDark;
    final color = enabled
        ? dark
              ? MacosColors.darkToolbarMenuForeground
              : spacious
              ? const Color(0xff262629)
              : _textColor
        : theme.brightness.resolve(
            MacosColors.disabledControlTextColor,
            MacosColors.disabledControlTextColor.darkColor,
          );
    Widget child = DefaultTextStyle(
      style: theme.typography.body.copyWith(
        fontSize: ToolbarOverflowMenu.fontSize,
        color: color,
        fontWeight: FontWeight.w400,
      ),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: ToolbarOverflowMenu.itemHeight,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: spacious ? 10 : 6,
          vertical: 3,
        ),
        child: Row(
          children: [
            if (widget.leading != null) ...[
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: ToolbarOverflowMenu.iconSize,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        spacious && enabled && _isHighlighted
                            ? (dark
                                  ? const Color(0xff82b8ff)
                                  : const Color(0xff1769ce))
                            : color,
                        BlendMode.srcIn,
                      ),
                      child: widget.leading!,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ToolbarOverflowMenu.iconSpacing),
            ],
            Expanded(child: Text(widget.label)),
            if (widget.shortcutLabel case final shortcut?) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Text(
                  shortcut,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.caption1.copyWith(
                    fontSize: 12,
                    color: dark
                        ? const Color(0xffb5b5be)
                        : const Color(0xff6b6b73),
                  ),
                ),
              ),
            ],
            if (hasSubMenu) ...[
              const SizedBox(width: 8),
              MacosIcon(CupertinoIcons.chevron_right, size: 12, color: color),
            ],
          ],
        ),
      ),
    );
    if (enabled) {
      child = MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
        },
        onExit: (_) {
          setState(() => _isHovered = false);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleOnTap,
          child: Focus(
            onKeyEvent: (FocusNode node, KeyEvent event) {
              if (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space) {
                if (event is KeyDownEvent) _handleOnTap();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            onFocusChange: _handleFocusChange,
            child: Container(
              decoration: BoxDecoration(
                color: _isHighlighted
                    ? dark
                          ? MacosColors.darkToolbarMenuHighlight
                          : spacious
                          ? const Color(0xffdceaff)
                          : theme.pulldownButtonTheme.highlightColor
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(spacious ? 6 : 5),
              ),
              child: child,
            ),
          ),
        ),
      );
    }
    return child;
  }
}
