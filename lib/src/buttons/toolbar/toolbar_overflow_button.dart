import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/library.dart';

/// A button to show at the far right side of the toolbar.
class ToolbarOverflowButton extends StatefulWidget {
  /// Builds a button to show at the far right side of the toolbar, when the
  /// toolbar actions are overflowing the available horizontal space.
  ///
  /// When clicked, it opens a [ToolbarOverflowMenu] holding all overflowed
  /// actions in a simplified menu.
  const ToolbarOverflowButton({
    super.key,
    required this.overflowContentBuilder,
    this.isDense = false,
    this.enabled = true,
    this.icon = CupertinoIcons.chevron_right_2,
    this.tooltipMessage,
    this.customIcon,
  });

  /// A function that builds the content of the overflowed actions menu.
  final WidgetBuilder overflowContentBuilder;

  /// Whether the icon button should be smaller in size (half the toolbar height).
  final bool isDense;

  /// Whether there are commands to show.
  final bool enabled;

  /// Icon displayed on the button.
  final IconData icon;

  /// Optional replacement for the visible glyph.
  final Widget? customIcon;

  /// Optional accessible label and tooltip for the button.
  final String? tooltipMessage;

  @override
  State<ToolbarOverflowButton> createState() => _ToolbarOverflowButtonState();
}

class _ToolbarOverflowButtonState extends State<ToolbarOverflowButton> {
  late final GlobalKey<ToolbarPopupState> popupKey;

  @override
  void initState() {
    super.initState();
    popupKey = GlobalKey<ToolbarPopupState>();
  }

  @override
  Widget build(BuildContext context) {
    final isMore = widget.icon == CupertinoIcons.ellipsis;
    final button = ToolBarIconButton(
      label: "",
      icon: widget.customIcon == null
          ? MacosIcon(widget.icon)
          : Opacity(opacity: widget.enabled ? 1 : .25, child: widget.customIcon),
      tooltipMessage: widget.tooltipMessage,
      onPressed: widget.enabled ? _openMenu : null,
      showLabel: widget.isDense,
    ).build(context, ToolbarItemDisplayMode.inToolbar);
    return ToolbarPopup(
      key: popupKey,
      content: widget.overflowContentBuilder,
      verticalOffset: isMore ? 18.0 : 8.0,
      horizontalOffset: 10.0,
      position: ToolbarPopupPosition.below,
      placement: ToolbarPopupPlacement.end,
      child: isMore && popupKey.currentState?.isOpen == true
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: MacosTheme.brightnessOf(context).isDark
                    ? const Color(0xff49494c)
                    : const Color(0xffe7e7ea),
                borderRadius: BorderRadius.circular(6),
              ),
              child: button,
            )
          : button,
    );
  }

  Future<void> _openMenu() async {
    final popup = popupKey.currentState;
    if (popup == null || popup.isOpen) return;
    final closed = popup.openPopup();
    setState(() {});
    await closed;
    if (mounted) setState(() {});
  }
}
