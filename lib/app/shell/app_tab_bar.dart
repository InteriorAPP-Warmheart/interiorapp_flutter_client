import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/app/shell/shell_tab.dart';
import 'package:interiorapp_flutter_client/app/shell/tab_provider.dart';
import 'package:interiorapp_flutter_client/app/shell/app_app_bar.dart';
import 'package:interiorapp_flutter_client/home/ui/screen/home_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/build_screen.dart';
import 'package:interiorapp_flutter_client/mypage/ui/screen/mypage_screen.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_screen.dart';
import 'package:interiorapp_flutter_client/core/theme/tab_bar_theme.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/store/ui/store_screen.dart';

class AppTabBar extends ConsumerStatefulWidget {
  const AppTabBar({super.key});

  @override
  ConsumerState<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends ConsumerState<AppTabBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showShowroomChrome = true;

  // 탭 변경 완료를 추적하기 위한 Completer
  Completer? _tabChangeCompleter;

  @override
  void initState() {
    super.initState();
    final int lastIndex = ShellTabs.active.length - 1;
    final int initialIndex = ref.read(tabProvider).clamp(0, lastIndex).toInt();
    _tabController = TabController(
      length: ShellTabs.active.length,
      vsync: this,
      initialIndex: initialIndex,
    );

    // 고른 탭은 tabProvider 하나가 정한다. 탭을 누르면 onTap이 provider를 바꾼다.
    // 폴드를 펴거나 접어 화면 폭이 바뀌면 TabBarView가 스크롤 위치를 다시 맞추다가
    // 컨트롤러를 옆 탭으로 옮기는 일이 있다. 그때는 provider 쪽으로 되돌린다.
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          _tabController.index != ref.read(tabProvider)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final int wanted = ref.read(tabProvider);
          if (_tabController.index != wanted) _tabController.index = wanted;
        });
      }
      // 탭 변경이 완료되면 Completer 완료
      if (!_tabController.indexIsChanging &&
          _tabChangeCompleter?.isCompleted == false) {
        _tabChangeCompleter?.complete();
      }
      if (_tabController.index != ShellTabs.active.indexOf(ShellTab.showroom) &&
          !_showShowroomChrome) {
        _showShowroomChrome = true;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(
      tabProvider,
    ); // 현재 탭 인덱스로 나중에 탭 변경 로직시 사용하면 됨

    // Provider 상태가 변경되면 TabController 업데이트
    if (_tabController.index != currentIndex) {
      _tabChangeCompleter = Completer();
      _tabController.animateTo(currentIndex);
    }

    return Scaffold(
      // 본문이 탭바 뒤로 이어진다. 막대 주변 여백은 투명해서 화면이 비친다.
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.appBarHeight(context)),
        child: const AppAppBar(),
      ),
      body: TabBarView(
        controller: _tabController,
        physics:
            const NeverScrollableScrollPhysics(), // 탭바 좌우 스크롤 방지 (커스텀 아이콘 넣기위해선 필수)
        children: [for (final tab in ShellTabs.active) _pageFor(tab)],
      ),
      bottomNavigationBar: _buildTab(
        visible:
            currentIndex != ShellTabs.active.indexOf(ShellTab.showroom) ||
            _showShowroomChrome,
      ),
    );
  }

  Widget _buildTab({required bool visible}) {
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    final double barHeight = AppTabBarTheme.height(context);
    final double slot =
        (MediaQuery.sizeOf(context).width - inset.horizontal) /
        ShellTabs.active.length;
    final double tabGap = slot < 84 ? 2 : ResponsiveSize.subGap(context) * 0.5;
    return ClipRect(
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 1.2),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOutCubic,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: !visible,
            child: ExcludeSemantics(
              excluding: !visible,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  inset.left,
                  AppTabBarTheme.floatGap,
                  inset.right,
                  AppTabBarTheme.bottomInset(context),
                ),
                child: DecoratedBox(
                  decoration: AppTabBarTheme.dock(barHeight),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(barHeight / 2),
                    // 탭 한 칸은 폭이 좁다. 글자를 크게 해도 이름이 잘리지 않게
                    // 탭바 글자만 배율을 덜 받는다.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.15,
                      child: SizedBox(
                      height: barHeight,
                      child: TabBar(
                        controller: _tabController,
                        padding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.symmetric(horizontal: tabGap),
                        labelColor: AppTabBarTheme.selectedColor,
                        unselectedLabelColor: AppTabBarTheme.unselectedColor,
                        labelStyle: AppTabBarTheme.labelStyle(context).copyWith(
                          fontSize:
                              (slot < 84 ? 11 : 12) *
                              ResponsiveSize.fontScale(context),
                        ),
                        unselectedLabelStyle:
                            AppTabBarTheme.unselectedLabelStyle(
                              context,
                            ).copyWith(
                              fontSize:
                                  (slot < 84 ? 11 : 12) *
                                  ResponsiveSize.fontScale(context),
                            ),
                        indicator: AppTabBarTheme.indicator,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        dividerHeight: 0,
                        splashFactory: NoSplash.splashFactory,
                        overlayColor: const WidgetStatePropertyAll(
                          Colors.transparent,
                        ),
                        onTap: (index) {
                          HapticFeedback.lightImpact();
                          ref.read(tabProvider.notifier).changeTab(index);
                        },
                        tabs: [
                          for (final tab in ShellTabs.active)
                            Tab(
                              height: barHeight,
                              icon: Icon(
                                tab.icon,
                                size: AppTabBarTheme.iconSize(context),
                              ),
                              iconMargin: const EdgeInsets.only(bottom: 2),
                              text: tab.label,
                            ),
                        ],
                      ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageFor(ShellTab tab) {
    return switch (tab) {
      ShellTab.home => const HomeScreen(),
      ShellTab.showroom => ShowroomScreen(
        onChromeVisibilityChanged: _setShowroomChromeVisible,
      ),
      ShellTab.store => const StoreScreen(),
      ShellTab.mySpace => const BuildScreen(),
      ShellTab.mypage => const MyPageScreen(),
    };
  }

  void _setShowroomChromeVisible(bool visible) {
    if (_showShowroomChrome == visible) return;
    setState(() => _showShowroomChrome = visible);
  }
}

// === 커스텀으로 이미지 아이콘으로 탭 생성하는 로직 ===
// Tab(
//   icon: imageToIcon(
//     context,
//     'assets/images/bone.png',
//     AppTabBarTheme.iconSize,
//     currentIndex == 1 ? Colors.blue : Colors.black,
//   ),
//   text: '식사관리',
// ),

// === style 폴더 만들어서 빼두기 ===
// Widget imageToIcon(
//   BuildContext context,
//   String imagePath,
//   double size,
//   Color color,
// ) {
//   return Image.asset(
//     imagePath,
//     width: size,
//     height: size,
//     fit: BoxFit.cover,
//     color: color,
//   );
// }
