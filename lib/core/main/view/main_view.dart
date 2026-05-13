import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/modules/home/view/home_view.dart';
import 'package:nittoseiko_health_care/modules/message/ui/message_list_page.dart';
import 'package:nittoseiko_health_care/modules/ranking/view/ranking_view.dart';
import 'package:nittoseiko_health_care/modules/settings/views/settings_view.dart';
import '../../values/app_color.dart';
import '../../values/app_style.dart';
import '../../../l10n/app_localizations.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isRefreshing = false;

  late final List<Widget> _pages = const [
    HomeView(key: PageStorageKey('home')),
    MessageView(key: PageStorageKey('message')),
    RankingView(key: PageStorageKey('ranking')),
    SettingsView(key: PageStorageKey('settings')),
  ];

  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  late final Animation<double> _animation =
  Tween<double>(begin: 0, end: 1).animate(_animationController);

  final PageStorageBucket _bucket = PageStorageBucket();

  Future<void> _refreshApp() async {
    setState(() => _isRefreshing = true);
    _animationController.repeat();

    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isRefreshing = false);
    _animationController.reset();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [
      l10n.t('home'),
      l10n.t('message'),
      l10n.t('ranking'),
      l10n.t('settings'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex], style: appbarTextStyleBlack),
        centerTitle: true,
        elevation: 1,
        actions: [
          RotationTransition(
            turns: _animation,
            child: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _isRefreshing ? null : _refreshApp,
              tooltip: l10n.t('refresh'),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          PageStorage(
            bucket: _bucket,
            child: IndexedStack(index: _currentIndex, children: _pages),
          ),
          if (_isRefreshing)
            Container(
              color: Colors.black.withOpacity(0.3),
              alignment: Alignment.center,
              child: const CircularProgressIndicator(),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (_isRefreshing) return;
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.colorPrimary,
        unselectedItemColor: AppColors.colorPrimaryGray,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: l10n.t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_outlined),
            label: l10n.t('message'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.grid_view),
            label: l10n.t('ranking'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.t('settings'),
          ),
        ],
      ),
    );
  }
}