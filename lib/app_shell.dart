import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/riwayat_screen.dart';
import 'screens/tentang_screen.dart';
import 'widgets/bottom_nav.dart';

/// Kerangka navigasi utama dengan 3 tab dan bottom navigation melayang.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialCity});

  final String? initialCity;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final ValueNotifier<String?> _searchRequest = ValueNotifier<String?>(null);
  final ValueNotifier<int> _historyVersion = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _searchRequest.addListener(_onSearchRequested);
  }

  void _onSearchRequested() {
    if (_searchRequest.value != null && _index != 0) {
      setState(() => _index = 0);
    }
  }

  void _onTabSelected(int i) {
    setState(() => _index = i);
    if (i == 1) {
      _historyVersion.value++;
    }
  }

  @override
  void dispose() {
    _searchRequest.removeListener(_onSearchRequested);
    _searchRequest.dispose();
    _historyVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            initialCity: widget.initialCity,
            searchRequest: _searchRequest,
            onSearchSuccess: () => _historyVersion.value++,
          ),
          RiwayatScreen(
            searchRequest: _searchRequest,
            historyVersion: _historyVersion,
          ),
          const TentangScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: AppBottomNav(
          index: _index,
          onTap: _onTabSelected,
        ),
      ),
    );
  }
}
