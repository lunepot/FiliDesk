import 'package:flutter/material.dart';
import 'package:filidesk/design/filidesk_design.dart';
import 'package:filidesk/mobile/pages/server_page.dart';
import 'package:filidesk/mobile/pages/settings_page.dart';
import 'package:filidesk/web/settings_page.dart';
import '../../common.dart';
import '../../common/widgets/chat_page.dart';
import '../../models/platform_model.dart';
import '../../models/state_model.dart';
import 'connection_page.dart';

abstract class PageShape extends Widget {
  final String title = "";
  final Widget icon = Icon(null);
  final List<Widget> appBarActions = [];
}

class HomePage extends StatefulWidget {
  static final homeKey = GlobalKey<HomePageState>();

  HomePage() : super(key: homeKey);

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  var _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;
  final List<PageShape> _pages = [];
  int _chatPageTabIndex = -1;
  bool get isChatPageCurrentTab => isAndroid
      ? _selectedIndex == _chatPageTabIndex
      : false; // change this when ios have chat page

  void refreshPages() {
    setState(() {
      initPages();
    });
  }

  @override
  void initState() {
    super.initState();
    initPages();
  }

  void initPages() {
    _pages.clear();
    if (!bind.isIncomingOnly()) {
      _pages.add(ConnectionPage(
        appBarActions: [],
      ));
    }
    if (isAndroid && !bind.isOutgoingOnly()) {
      _chatPageTabIndex = _pages.length;
      _pages.addAll([ChatPage(type: ChatPageType.mobileMain), ServerPage()]);
    }
    _pages.add(SettingsPage());
  }

  void _onTabTap(int index) => setState(() {
        // close chat overlay when go chat page
        if (_selectedIndex != index) {
          _selectedIndex = index;
          if (isChatPageCurrentTab) {
            gFFI.chatModel.hideChatIconOverlay();
            gFFI.chatModel.hideChatWindowOverlay();
            gFFI.chatModel
                .mobileClearClientUnread(gFFI.chatModel.currentKey.connId);
          }
        }
      });

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final page = _pages.elementAt(_selectedIndex);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return WillPopScope(
        onWillPop: () async {
          if (_selectedIndex != 0) {
            setState(() {
              _selectedIndex = 0;
            });
          } else {
            return true;
          }
          return false;
        },
        child: Scaffold(
          backgroundColor: colors.background,
          // Content scrolls under the floating glass tab bar.
          extendBody: true,
          bottomNavigationBar: _GlassTabBar(
            key: navigationBarKey,
            items: _pages
                .map((page) =>
                    BottomNavigationBarItem(icon: page.icon, label: page.title))
                .toList(),
            currentIndex: _selectedIndex,
            onTap: _onTabTap,
          ),
          body: Column(
            children: [
              SafeArea(
                bottom: false,
                child: _PageHeader(
                  title: _headerTitle(context, page),
                  actions: page.appBarActions,
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  switchInCurve: const Cubic(0.32, 0.72, 0, 1),
                  switchOutCurve: const Cubic(0.32, 0.72, 0, 1),
                  layoutBuilder: (currentChild, previousChildren) =>
                      Stack(fit: StackFit.expand, children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ]),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_selectedIndex),
                    child: page,
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  /// Large title lives in the content, not in a solid app bar. The chat tab
  /// keeps its peer identity header when a conversation is open.
  Widget _headerTitle(BuildContext context, PageShape page) {
    final currentUser = gFFI.chatModel.currentUser;
    final currentKey = gFFI.chatModel.currentKey;
    if (isChatPageCurrentTab &&
        currentUser != null &&
        currentKey.peerId.isNotEmpty) {
      return appTitle();
    }
    return Text(page.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: FDType.largeTitle(context));
  }

  Widget appTitle() {
    final currentUser = gFFI.chatModel.currentUser;
    final currentKey = gFFI.chatModel.currentKey;
    if (isChatPageCurrentTab &&
        currentUser != null &&
        currentKey.peerId.isNotEmpty) {
      final connected =
          gFFI.serverModel.clients.any((e) => e.id == currentKey.connId);
      final colors = FDColors.of(context);
      return Row(
        children: [
          Tooltip(
            message: currentKey.isOut
                ? translate('Outgoing connection')
                : translate('Incoming connection'),
            child: Container(
              width: 36,
              height: 36,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: colors.fill),
              child: Icon(
                currentKey.isOut
                    ? Icons.call_made_rounded
                    : Icons.call_received_rounded,
                size: 18,
                color: colors.secondaryLabel,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        currentUser.firstName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FDType.title3(context),
                      ),
                    ),
                    if (connected)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: colors.green),
                      ),
                  ],
                ),
                Text(
                  currentUser.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.footnote(context)
                      .copyWith(color: colors.secondaryLabel),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Text(bind.mainGetAppNameSync(),
        style: FDType.largeTitle(context));
  }
}

/// Page header: large title in content, the page's existing appBarActions
/// presented as circular glass buttons at the top right.
class _PageHeader extends StatelessWidget {
  final Widget title;
  final List<Widget> actions;

  const _PageHeader({required this.title, required this.actions});

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: title),
          for (final action in actions) ...[
            const SizedBox(width: 10),
            GlassSurface(
              radius: 999,
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: 44,
                height: 44,
                child: IconTheme(
                  data: IconThemeData(size: 20, color: colors.label),
                  child: IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    child: Center(child: action),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Floating glass capsule tab bar, inset from the screen edges, with
/// a sliding selected pill. It extends [BottomNavigationBar] on purpose:
/// server_page.dart and chat_model.dart reach this bar through
/// [navigationBarKey] and cast it to BottomNavigationBar to read
/// currentIndex / call onTap, so the type contract must not change.
class _GlassTabBar extends BottomNavigationBar {
  _GlassTabBar({
    super.key,
    required super.items,
    required super.currentIndex,
    required super.onTap,
  }) : super(type: BottomNavigationBarType.fixed);

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(21, 8, 21, bottomInset > 0 ? 21 : 16),
      child: GlassSurface(
        radius: 999,
        padding: const EdgeInsets.all(5),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / items.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: const Cubic(0.32, 0.72, 0, 1),
                  left: itemWidth * currentIndex,
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.fill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(child: _tabItem(context, i)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tabItem(BuildContext context, int index) {
    final colors = FDColors.of(context);
    final item = items[index];
    final selected = index == currentIndex;
    final color = selected ? colors.label : colors.secondaryLabel;
    Widget tab = Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: FDPressable(
        onTap: () => onTap?.call(index),
        child: SizedBox(
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconTheme(
                data: IconThemeData(size: 24, color: color),
                child: selected ? (item.activeIcon ?? item.icon) : item.icon,
              ),
              const SizedBox(height: 3),
              Text(
                item.label ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FDType.caption2(context).copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (item.tooltip != null) {
      tab = Tooltip(message: item.tooltip!, child: tab);
    }
    return tab;
  }
}

class WebHomePage extends StatelessWidget {
  final connectionPage =
      ConnectionPage(appBarActions: <Widget>[const WebSettingsPage()]);

  @override
  Widget build(BuildContext context) {
    stateGlobal.isInMainPage = true;
    handleUnilink(context);
    return Scaffold(
      backgroundColor: FDColors.of(context).background,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: _PageHeader(
              title: Text("${bind.mainGetAppNameSync()} (Preview)",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.largeTitle(context)),
              actions: connectionPage.appBarActions,
            ),
          ),
          Expanded(child: connectionPage),
        ],
      ),
    );
  }

  handleUnilink(BuildContext context) {
    if (webInitialLink.isEmpty) {
      return;
    }
    final link = webInitialLink;
    webInitialLink = '';
    final splitter = ["/#/", "/#", "#/", "#"];
    var fakelink = '';
    for (var s in splitter) {
      if (link.contains(s)) {
        var list = link.split(s);
        if (list.length < 2 || list[1].isEmpty) {
          return;
        }
        list.removeAt(0);
        fakelink = "filidesk://${list.join(s)}";
        break;
      }
    }
    if (fakelink.isEmpty) {
      return;
    }
    final uri = Uri.tryParse(fakelink);
    if (uri == null) {
      return;
    }
    final args = urlLinkToCmdArgs(uri);
    if (args == null || args.isEmpty) {
      return;
    }
    bool isFileTransfer = false;
    bool isViewCamera = false;
    bool isTerminal = false;
    String? id;
    String? password;
    var loginMethod = '';
    for (int i = 0; i < args.length; i++) {
      switch (args[i]) {
        case '--connect':
        case '--play':
          id = args[i + 1];
          i++;
          break;
        case '--file-transfer':
          isFileTransfer = true;
          id = args[i + 1];
          i++;
          break;
        case '--view-camera':
          isViewCamera = true;
          id = args[i + 1];
          i++;
          break;
        case '--terminal':
          isTerminal = true;
          id = args[i + 1];
          i++;
          break;
        case '--terminal-admin':
          setEnvTerminalAdmin();
          isTerminal = true;
          id = args[i + 1];
          i++;
          break;
        case '--password':
          password = args[i + 1];
          i++;
          break;
        case '--request-approval':
          loginMethod = 'request-approval';
          break;
        default:
          break;
      }
    }
    if (id != null) {
      connect(context, id, 
        isFileTransfer: isFileTransfer, 
        isViewCamera: isViewCamera, 
        isTerminal: isTerminal,
        loginMethod: loginMethod,
        password: password);
    }
  }
}
