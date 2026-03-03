import 'package:flutter/material.dart';

class DashboardTabItem {
  final String label;
  final IconData icon;
  final Widget child;

  const DashboardTabItem({
    required this.label,
    required this.icon,
    required this.child,
  });
}

class DashboardDrawerAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const DashboardDrawerAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}

class RoleDashboardScaffold extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color color;
  final List<DashboardTabItem> tabs;
  final List<DashboardDrawerAction> drawerActions;
  final Future<void> Function()? onRefresh;

  const RoleDashboardScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.tabs,
    required this.drawerActions,
    this.onRefresh,
  });

  @override
  State<RoleDashboardScaffold> createState() => _RoleDashboardScaffoldState();
}

class _RoleDashboardScaffoldState extends State<RoleDashboardScaffold> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currentTab = widget.tabs[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(currentTab.label),
            Text(widget.title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        centerTitle: false,
        actions: [
          if (widget.onRefresh != null)
            IconButton(
              onPressed: () => widget.onRefresh!.call(),
              icon: const Icon(Icons.refresh),
              tooltip: 'Rafraîchir',
            ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.color,
                      widget.color.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: widget.drawerActions.length,
                  itemBuilder: (context, index) {
                    final action = widget.drawerActions[index];
                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 180 + (index * 40)),
                      tween: Tween(begin: 0, end: 1),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(12 * (1 - value), 0),
                            child: child,
                          ),
                        );
                      },
                      child: ListTile(
                        leading: Icon(action.icon),
                        title: Text(action.label),
                        onTap: () {
                          Navigator.pop(context);
                          action.onTap();
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: widget.tabs[_currentIndex].child,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        elevation: 8,
        height: 72,
        destinations: widget.tabs
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.icon),
                label: tab.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
