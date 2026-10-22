import 'package:flutter/material.dart';

import 'tab_host.dart';

/// Owns one [TabHostController] per tab so the shell's bottom bar can ask for
/// a scroll-to-top on a re-tap.
class LazyTabsController {
  LazyTabsController(this.count)
    : hosts = List.generate(count, (_) => TabHostController());

  final int count;
  final List<TabHostController> hosts;

  /// Re-tap on the active tab: scroll its page back to the top.
  void retap(int index) => hosts[index].scrollToTop(animate: true);

  void dispose() {
    for (final host in hosts) {
      host.dispose();
    }
  }
}

/// Tab bodies in an IndexedStack, built on first visit only. The tab index
/// comes from [listenable] so only this stack (not the whole shell) updates;
/// a tab's first build runs one frame after the bar highlights it, and
/// hidden tabs have tickers off and are reset to the top.
class LazyTabStack extends StatefulWidget {
  const LazyTabStack({
    super.key,
    required this.controller,
    required this.listenable,
    required this.currentIndex,
    required this.tabs,
  });

  final LazyTabsController controller;
  final Listenable listenable;
  final int Function() currentIndex;
  final List<Widget> tabs;

  @override
  State<LazyTabStack> createState() => _LazyTabStackState();
}

class _LazyTabStackState extends State<LazyTabStack> {
  late final List<Widget?> _hosts = List.filled(widget.tabs.length, null);
  late int _current = widget.currentIndex();
  late final Set<int> _visited = {_current};

  @override
  void initState() {
    super.initState();
    widget.controller.hosts[_current].setActive(active: true);
    widget.listenable.addListener(_handleChange);
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_handleChange);
    super.dispose();
  }

  void _handleChange() {
    final next = widget.currentIndex();
    if (next == _current) return;
    widget.controller.hosts[_current].setActive(active: false);
    _current = next;
    final isFirstVisit = !_visited.contains(next);
    widget.controller.hosts[next].setActive(active: true);
    setState(() {});
    if (isFirstVisit) {
      // The bar already shows the new highlight; build the body next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _current != next) return;
        setState(() => _visited.add(next));
      });
    }
  }

  Widget _host(int i) => _hosts[i] ??= TabHost(
    controller: widget.controller.hosts[i],
    child: widget.tabs[i],
  );

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _current,
      children: [
        for (var i = 0; i < widget.tabs.length; i++)
          _visited.contains(i) ? _host(i) : const SizedBox.shrink(),
      ],
    );
  }
}
