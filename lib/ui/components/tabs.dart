import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';

/// Text tabs with a coral underline that slides to the selected tab.
/// The parent owns [selectedIndex]; this widget keeps its controller in sync.
class UnderlineTabs extends StatefulWidget {
  const UnderlineTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.showDivider = true,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool showDivider;

  @override
  State<UnderlineTabs> createState() => _UnderlineTabsState();
}

class _UnderlineTabsState extends State<UnderlineTabs>
    with TickerProviderStateMixin {
  late TabController _controller = _create();

  TabController _create() => TabController(
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    animationDuration: OPMotion.medium,
    vsync: this,
  );

  @override
  void didUpdateWidget(covariant UnderlineTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      _controller.dispose();
      _controller = _create();
    } else if (_controller.index != widget.selectedIndex) {
      _controller.animateTo(widget.selectedIndex, curve: OPMotion.enter);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: _controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerColor: widget.showDivider ? context.op.border : Colors.transparent,
      labelPadding: const EdgeInsetsDirectional.only(end: 28),
      padding: EdgeInsets.zero,
      onTap: widget.onChanged,
      tabs: [for (final label in widget.tabs) Tab(height: 48, text: label)],
    );
  }
}
