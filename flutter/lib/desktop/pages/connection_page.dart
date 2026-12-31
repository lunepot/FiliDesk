// main window right pane

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:filidesk/consts.dart';
import 'package:filidesk/design/filidesk_design.dart';
import 'package:filidesk/desktop/widgets/popup_menu.dart';
import 'package:filidesk/models/state_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:window_manager/window_manager.dart';
import 'package:filidesk/models/peer_model.dart';

import '../../common.dart';
import '../../common/formatter/id_formatter.dart';
import '../../common/widgets/peer_tab_page.dart';
import '../../common/widgets/autocomplete.dart';
import '../../models/platform_model.dart';
import '../../desktop/widgets/material_mod_popup_menu.dart' as mod_menu;

class OnlineStatusWidget extends StatefulWidget {
  const OnlineStatusWidget({Key? key, this.onSvcStatusChanged})
      : super(key: key);

  final VoidCallback? onSvcStatusChanged;

  @override
  State<OnlineStatusWidget> createState() => _OnlineStatusWidgetState();
}

/// State for the connection page.
class _OnlineStatusWidgetState extends State<OnlineStatusWidget> {
  final _svcStopped = Get.find<RxBool>(tag: 'stop-service');
  final _svcIsUsingPublicServer = true.obs;
  Timer? _updateTimer;

  void onUsePublicServerGuide() {
    const url = "https://github.com/lunepot/FiliDesk/blob/main/docs/PRIVACY.md";
    canLaunchUrlString(url).then((can) {
      if (can) {
        launchUrlString(url);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _updateTimer = periodic_immediate(Duration(seconds: 1), () async {
      updateStatus();
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FDColors.of(context);
    final isIncomingOnly = bind.isIncomingOnly();

    startServiceWidget() => Offstage(
          offstage: !_svcStopped.value,
          child: FDPressable(
            onTap: () async {
              await start_service(true);
            },
            child: Text(translate("Start service"),
                style: FDType.footnote(context)
                    .copyWith(color: c.accent, fontWeight: FontWeight.w600)),
          ),
        );

    setupServerWidget() => Flexible(
          child: Offstage(
            offstage: !(!_svcStopped.value &&
                stateGlobal.svcStatus.value == SvcStatus.ready &&
                _svcIsUsingPublicServer.value),
            child: FDPressable(
              onTap: onUsePublicServerGuide,
              child: Text(
                translate('setup_server_tip'),
                style: FDType.footnote(context)
                    .copyWith(color: c.accent),
              ),
            ),
          ),
        );

    statusPill() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: c.fill,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _svcStopped.value ||
                          stateGlobal.svcStatus.value ==
                              SvcStatus.connecting
                      ? c.orange
                      : (stateGlobal.svcStatus.value == SvcStatus.ready
                          ? c.green
                          : c.red),
                ),
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: _buildConnStatusMsg(context),
              ),
            ],
          ),
        );

    return Obx(() => isIncomingOnly
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              statusPill(),
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 12),
                child: startServiceWidget(),
              ),
            ],
          )
        : Row(
            children: [
              statusPill(),
              if (!_svcStopped.value) const SizedBox(width: 10),
              startServiceWidget(),
              const SizedBox(width: 10),
              setupServerWidget(),
            ],
          ));
  }

  _buildConnStatusMsg(BuildContext context) {
    widget.onSvcStatusChanged?.call();
    final c = FDColors.of(context);
    return Text(
      _svcStopped.value
          ? translate("Service is not running")
          : stateGlobal.svcStatus.value == SvcStatus.connecting
              ? translate("connecting_status")
              : stateGlobal.svcStatus.value == SvcStatus.notReady
                  ? translate("not_ready_status")
                  : translate('Ready'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: FDType.footnote(context)
          .copyWith(color: c.secondaryLabel, fontWeight: FontWeight.w500),
    );
  }

  updateStatus() async {
    final status =
        jsonDecode(await bind.mainGetConnectStatus()) as Map<String, dynamic>;
    final statusNum = status['status_num'] as int;
    if (statusNum == 0) {
      stateGlobal.svcStatus.value = SvcStatus.connecting;
    } else if (statusNum == -1) {
      stateGlobal.svcStatus.value = SvcStatus.notReady;
    } else if (statusNum == 1) {
      stateGlobal.svcStatus.value = SvcStatus.ready;
    } else {
      stateGlobal.svcStatus.value = SvcStatus.notReady;
    }
    _svcIsUsingPublicServer.value = await bind.mainIsUsingPublicServer();
    try {
      stateGlobal.videoConnCount.value = status['video_conn_count'] as int;
    } catch (_) {}
  }
}

/// Connection page for connecting to a remote peer.
class ConnectionPage extends StatefulWidget {
  const ConnectionPage({Key? key}) : super(key: key);

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

/// State for the connection page.
class _ConnectionPageState extends State<ConnectionPage>
    with SingleTickerProviderStateMixin, WindowListener {
  /// Controller for the id input bar.
  final _idController = IDTextEditingController();

  final RxBool _idInputFocused = false.obs;
  final FocusNode _idFocusNode = FocusNode();
  final TextEditingController _idEditingController = TextEditingController();

  String selectedConnectionType = 'Connect';

  bool isWindowMinimized = false;

  final AllPeersLoader _allPeersLoader = AllPeersLoader();

  // https://github.com/flutter/flutter/issues/157244
  Iterable<Peer> _autocompleteOpts = [];

  final _menuOpen = false.obs;

  @override
  void initState() {
    super.initState();
    _allPeersLoader.init(setState);
    _idFocusNode.addListener(onFocusChanged);
    if (_idController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final lastRemoteId = await bind.mainGetLastRemoteId();
        if (lastRemoteId != _idController.id) {
          setState(() {
            _idController.id = lastRemoteId;
          });
        }
      });
    }
    Get.put<TextEditingController>(_idEditingController);
    Get.put<IDTextEditingController>(_idController);
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    _idController.dispose();
    windowManager.removeListener(this);
    _allPeersLoader.clear();
    _idFocusNode.removeListener(onFocusChanged);
    _idFocusNode.dispose();
    _idEditingController.dispose();
    if (Get.isRegistered<IDTextEditingController>()) {
      Get.delete<IDTextEditingController>();
    }
    if (Get.isRegistered<TextEditingController>()) {
      Get.delete<TextEditingController>();
    }
    super.dispose();
  }

  @override
  void onWindowEvent(String eventName) {
    super.onWindowEvent(eventName);
    if (eventName == 'minimize') {
      isWindowMinimized = true;
    } else if (eventName == 'maximize' || eventName == 'restore') {
      if (isWindowMinimized && isWindows) {
        // windows can't update when minimized.
        Get.forceAppUpdate();
      }
      isWindowMinimized = false;
    }
  }

  @override
  void onWindowEnterFullScreen() {
    // Remove edge border by setting the value to zero.
    stateGlobal.resizeEdgeSize.value = 0;
  }

  @override
  void onWindowLeaveFullScreen() {
    // Restore edge border to default edge size.
    stateGlobal.resizeEdgeSize.value = stateGlobal.isMaximized.isTrue
        ? kMaximizeEdgeSize
        : windowResizeEdgeSize;
  }

  @override
  void onWindowClose() {
    super.onWindowClose();
    bind.mainOnMainWindowClose();
  }

  void onFocusChanged() {
    _idInputFocused.value = _idFocusNode.hasFocus;
    if (_idFocusNode.hasFocus) {
      if (_allPeersLoader.needLoad) {
        _allPeersLoader.getAllPeers();
      }

      final textLength = _idEditingController.value.text.length;
      // Select all to facilitate removing text, just following the behavior of address input of chrome.
      _idEditingController.selection =
          TextSelection(baseOffset: 0, extentOffset: textLength);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = FDColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 30, 32, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FDLargeTitleHeader(
            title: translate('Control Remote Desktop'),
            trailing: Tooltip(
              waitDuration: const Duration(milliseconds: 300),
              message: translate("id_input_tip"),
              child: Icon(
                Icons.help_outline_outlined,
                size: 20,
                color: c.tertiaryLabel,
              ),
            ),
          ),
          const SizedBox(height: 22),
          _buildRemoteIDTextField(context),
          const SizedBox(height: 26),
          Expanded(child: PeerTabPage()),
        ],
      ),
    );
  }

  /// Callback for the connect button.
  /// Connects to the selected peer.
  void onConnect(
      {bool isFileTransfer = false,
      bool isViewCamera = false,
      bool isTerminal = false,
      bool isTcpTunneling = false}) {
    var id = _idController.id;
    connect(context, id,
        isFileTransfer: isFileTransfer,
        isViewCamera: isViewCamera,
        isTerminal: isTerminal,
        isTcpTunneling: isTcpTunneling);
  }

  MenuEntrySubMenu<String> _requestApprovalMenu(BuildContext context) {
    MenuEntryButton<String> action(String title,
            {bool isFileTransfer = false,
            bool isViewCamera = false,
            bool isTerminal = false,
            bool isTcpTunneling = false}) =>
        MenuEntryButton<String>(
          childBuilder: (style) => Text(translate(title), style: style),
          proc: () => connect(context, _idController.id,
              loginMethod: 'request-approval',
              isFileTransfer: isFileTransfer,
              isViewCamera: isViewCamera,
              isTerminal: isTerminal,
              isTcpTunneling: isTcpTunneling),
          padding: EdgeInsets.symmetric(horizontal: kDesktopMenuPadding.left),
          dismissOnClicked: true,
        );

    return MenuEntrySubMenu<String>(
      text: translate('Request approval'),
      dismissParentOnCanceled: true,
      padding: EdgeInsets.symmetric(horizontal: kDesktopMenuPadding.left),
      arrowScale: MenuConfig.iconScale,
      entries: [
        action('Connect'),
        action('Transfer file', isFileTransfer: true),
        if (!isViewCameraMenuHidden()) action('View camera', isViewCamera: true),
        if (!isTerminalMenuHidden())
          action('${translate('Terminal')} (beta)', isTerminal: true),
        if (isDesktop && !isTcpTunnelingMenuHidden())
          action('TCP tunneling', isTcpTunneling: true),
      ],
    );
  }

  /// Prominent connect card: capsule ID field, primary Connect capsule,
  /// and the overflow menu for the other connection types.
  Widget _buildRemoteIDTextField(BuildContext context) {
    final c = FDColors.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
      constraints: const BoxConstraints(maxWidth: 640),
      decoration: BoxDecoration(
        color: c.isDark ? c.card : c.background,
        borderRadius: BorderRadius.circular(26),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: RawAutocomplete<Peer>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text == '') {
                    _autocompleteOpts = const Iterable<Peer>.empty();
                  } else if (_allPeersLoader.peers.isEmpty &&
                      !_allPeersLoader.isPeersLoaded) {
                    Peer emptyPeer = Peer(
                      id: '',
                      username: '',
                      hostname: '',
                      alias: '',
                      platform: '',
                      tags: [],
                      hash: '',
                      password: '',
                      forceAlwaysRelay: false,
                      rdpPort: '',
                      rdpUsername: '',
                      loginName: '',
                      device_group_name: '',
                      note: '',
                    );
                    _autocompleteOpts = [emptyPeer];
                  } else {
                    String textWithoutSpaces =
                        textEditingValue.text.replaceAll(" ", "");
                    if (int.tryParse(textWithoutSpaces) != null) {
                      textEditingValue = TextEditingValue(
                        text: textWithoutSpaces,
                        selection: textEditingValue.selection,
                      );
                    }
                    String textToFind = textEditingValue.text.toLowerCase();
                    _autocompleteOpts = _allPeersLoader.peers
                        .where((peer) =>
                            peer.id.toLowerCase().contains(textToFind) ||
                            peer.username
                                .toLowerCase()
                                .contains(textToFind) ||
                            peer.hostname
                                .toLowerCase()
                                .contains(textToFind) ||
                            peer.alias.toLowerCase().contains(textToFind))
                        .toList();
                    _allPeersLoader.queryOnlines(_autocompleteOpts);
                  }
                  return _autocompleteOpts;
                },
                focusNode: _idFocusNode,
                textEditingController: _idEditingController,
                fieldViewBuilder: (
                  BuildContext context,
                  TextEditingController fieldTextEditingController,
                  FocusNode fieldFocusNode,
                  VoidCallback onFieldSubmitted,
                ) {
                  updateTextAndPreserveSelection(
                      fieldTextEditingController, _idController.text);
                  return Obx(() => AnimatedContainer(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        curve: const Cubic(0.32, 0.72, 0, 1),
                        height: 54,
                        decoration: BoxDecoration(
                          color: c.isDark ? c.cardElevated : c.card,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _idInputFocused.value
                                ? c.accent
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: TextField(
                          autocorrect: false,
                          enableSuggestions: false,
                          keyboardType: TextInputType.visiblePassword,
                          focusNode: fieldFocusNode,
                          style: FDType.title2(context).copyWith(
                            letterSpacing: 0.4,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ],
                          ),
                          maxLines: 1,
                          cursorColor: c.accent,
                          decoration: InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            counterText: '',
                            hintText: _idInputFocused.value
                                ? null
                                : translate('Enter Remote ID'),
                            hintStyle: FDType.title2(context).copyWith(
                                color: c.tertiaryLabel,
                                fontWeight: FontWeight.w600),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 10),
                          ),
                          controller: fieldTextEditingController,
                          inputFormatters: [IDTextInputFormatter()],
                          onChanged: (v) {
                            _idController.id = v;
                          },
                          onSubmitted: (_) {
                            onConnect();
                          },
                        ).workaroundFreezeLinuxMint(),
                      ));
                },
                onSelected: (option) {
                  setState(() {
                    _idController.id = option.id;
                    FocusScope.of(context).unfocus();
                  });
                },
                optionsViewBuilder: (BuildContext context,
                    AutocompleteOnSelected<Peer> onSelected,
                    Iterable<Peer> options) {
                  options = _autocompleteOpts;
                  double maxHeight = options.length * 50;
                  if (options.length == 1) {
                    maxHeight = 52;
                  } else if (options.length == 3) {
                    maxHeight = 146;
                  } else if (options.length == 4) {
                    maxHeight = 193;
                  }
                  maxHeight = maxHeight.clamp(0, 200);

                  return Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: c.separator),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Material(
                            color: c.card,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: maxHeight,
                                maxWidth: 420,
                              ),
                              child: _allPeersLoader.peers.isEmpty &&
                                      !_allPeersLoader.isPeersLoaded
                                  ? const SizedBox(
                                      height: 80,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ))
                                  : Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              vertical: 6),
                                      child: ListView(
                                        children: options
                                            .map((peer) =>
                                                AutocompletePeerTile(
                                                    onSelect: () =>
                                                        onSelected(peer),
                                                    peer: peer))
                                            .toList(),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ),
          const SizedBox(width: 12),
          FDPrimaryButton(
            label: translate("Connect"),
            onPressed: () {
              onConnect();
            },
          ),
          const SizedBox(width: 10),
          StatefulBuilder(
            builder: (context, setState) {
              var offset = Offset(0, 0);
              return Obx(() => FDPressable(
                    onTap: () async {
                      _menuOpen.value = true;
                      final x = offset.dx;
                      final y = offset.dy;
                      await mod_menu
                          .showMenu(
                        context: context,
                        position: RelativeRect.fromLTRB(x, y, x, y),
                        items: [
                          (
                            'Transfer file',
                            () => onConnect(isFileTransfer: true)
                          ),
                          if (!isViewCameraMenuHidden())
                            (
                              'View camera',
                              () => onConnect(isViewCamera: true)
                            ),
                          if (!isTerminalMenuHidden())
                            (
                              '${translate('Terminal')} (beta)',
                              () => onConnect(isTerminal: true)
                            ),
                          // `connect` routes this through the
                          // desktop path only; the peer card gates
                          // it the same way.
                          if (isDesktop && !isTcpTunnelingMenuHidden())
                            (
                              'TCP tunneling',
                              () => onConnect(isTcpTunneling: true)
                            ),
                        ]
                            .map<MenuEntryBase<String>>(
                                (e) => MenuEntryButton<String>(
                                      childBuilder: (TextStyle? style) =>
                                          Text(
                                        translate(e.$1),
                                        style: style,
                                      ),
                                      proc: () => e.$2(),
                                      padding: EdgeInsets.symmetric(
                                          horizontal:
                                              kDesktopMenuPadding.left),
                                      dismissOnClicked: true,
                                    ))
                            .followedBy([
                              MenuEntryDivider<String>(),
                              _requestApprovalMenu(context),
                            ])
                            .map((e) => e.build(
                                context,
                                const MenuConfig(
                                    commonColor:
                                        CustomPopupMenuTheme.commonColor,
                                    height: CustomPopupMenuTheme.height,
                                    dividerHeight:
                                        CustomPopupMenuTheme.dividerHeight)))
                            .expand((i) => i)
                            .toList(),
                        elevation: 8,
                      )
                          .then((_) {
                        _menuOpen.value = false;
                      });
                    },
                    child: Listener(
                      onPointerDown: (e) {
                        offset = e.position;
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c.isDark ? c.cardElevated : c.card,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedRotation(
                          turns: _menuOpen.value ? 0.5 : 0,
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 320),
                          curve: const Cubic(0.32, 0.72, 0, 1),
                          child: Icon(IconFont.more,
                              size: 16, color: c.secondaryLabel),
                        ),
                      ),
                    ),
                  ));
            },
          ),
        ],
      ),
      ),
    );
  }
}
