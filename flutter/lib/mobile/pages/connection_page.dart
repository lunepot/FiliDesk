import 'dart:async';

import 'package:auto_size_text_field/auto_size_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:filidesk/common/formatter/id_formatter.dart';
import 'package:filidesk/common/widgets/connection_page_title.dart';
import 'package:filidesk/design/filidesk_design.dart';
import 'package:filidesk/models/server_model.dart';
import 'package:filidesk/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:filidesk/models/peer_model.dart';

import '../../common.dart';
import '../../common/widgets/peer_tab_page.dart';
import '../../common/widgets/autocomplete.dart';
import '../../consts.dart';
import '../../models/model.dart';
import '../../models/platform_model.dart';
import 'home_page.dart';

/// Connection page for connecting to a remote peer.
class ConnectionPage extends StatefulWidget implements PageShape {
  ConnectionPage({Key? key, required this.appBarActions}) : super(key: key);

  @override
  final icon = const Icon(Icons.desktop_mac_outlined);

  @override
  final title = translate("Connection");

  @override
  final List<Widget> appBarActions;

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

/// State for the connection page.
class _ConnectionPageState extends State<ConnectionPage> {
  /// Controller for the id input bar.
  final _idController = IDTextEditingController();
  final RxBool _idEmpty = true.obs;

  final FocusNode _idFocusNode = FocusNode();
  final TextEditingController _idEditingController = TextEditingController();

  final AllPeersLoader _allPeersLoader = AllPeersLoader();

  StreamSubscription? _uniLinksSubscription;

  // https://github.com/flutter/flutter/issues/157244
  Iterable<Peer> _autocompleteOpts = [];

  _ConnectionPageState() {
    if (!isWeb) _uniLinksSubscription = listenUniLinks();
    _idController.addListener(() {
      _idEmpty.value = _idController.text.isEmpty;
    });
    Get.put<IDTextEditingController>(_idController);
  }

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
    if (!isWeb && !bind.isOutgoingOnly()) {
      // The this-device card reads the same model as the share-screen tab;
      // make sure it is populated before that tab is ever opened.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        gFFI.serverModel.fetchID();
        gFFI.serverModel.updatePasswordModel();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<FfiModel>(context);
    // The large title and actions are owned by the home shell header;
    // this page is the content under it, scrolling beneath the tab bar.
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: kMobilePageConstraints,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              sliver: SliverList(
                  delegate: SliverChildListDelegate([
                if (!bind.isCustomClient() && !isIOS)
                  Obx(() => _buildUpdateUI(stateGlobal.updateUrl.value)),
                if (!isWeb && !bind.isOutgoingOnly()) ...[
                  _buildThisDeviceCard(),
                  const SizedBox(height: 28),
                ],
                _buildRemoteIDTextField(),
                const SizedBox(height: 24),
              ])),
            ),
            SliverFillRemaining(
              hasScrollBody: true,
              child: Padding(
                // Clearance so the last peer row is never trapped under
                // the floating tab bar (no tab bar on web).
                padding:
                    EdgeInsets.fromLTRB(20, 0, 20, isWeb ? 20 : 104),
                child: PeerTabPage(),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// This device: ID, one-time password and rendezvous status, reading the
  /// same ServerModel bindings as the share-screen tab.
  Widget _buildThisDeviceCard() {
    final colors = FDColors.of(context);
    final serverModel = gFFI.serverModel;
    return AnimatedBuilder(
      animation: Listenable.merge([
        serverModel,
        serverModel.serverId,
        serverModel.serverPasswd,
      ]),
      builder: (context, _) {
        final showOneTime = serverModel.approveMode != 'click' &&
            serverModel.verificationMethod != kUsePermanentPassword;
        final id = serverModel.serverId.value.text;
        final password = serverModel.serverPasswd.value.text;
        return FDGroupedCard(
          header: translate('Your Device'),
          children: [
            _deviceValueRow(
              label: translate('ID'),
              value: id,
              actions: [
                _roundIconButton(Icons.copy_outlined,
                    onPressed: () => onCopyId(id.trim())),
              ],
            ),
            _deviceValueRow(
              label: translate('One-time Password'),
              value: showOneTime ? password : '-',
              actions: showOneTime
                  ? [
                      _roundIconButton(Icons.refresh,
                          onPressed: () =>
                              bind.mainUpdateTemporaryPassword()),
                      _roundIconButton(Icons.copy_outlined, onPressed: () {
                        Clipboard.setData(
                            ClipboardData(text: password.trim()));
                        showToast(translate('Copied'));
                      }),
                    ]
                  : const [],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: serverModel.connectStatus > 0
                          ? colors.green
                          : serverModel.connectStatus == 0
                              ? colors.orange
                              : colors.red,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      translate(serverModel.connectStatus > 0
                          ? 'Ready'
                          : serverModel.connectStatus == 0
                              ? 'connecting_status'
                              : 'not_ready_status'),
                      style: FDType.subhead(context)
                          .copyWith(color: colors.secondaryLabel),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _deviceValueRow({
    required String label,
    required String value,
    required List<Widget> actions,
  }) {
    final colors = FDColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: FDType.footnote(context)
                        .copyWith(color: colors.secondaryLabel)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.title2(context).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          for (final action in actions) ...[
            const SizedBox(width: 8),
            action,
          ],
        ],
      ),
    );
  }

  Widget _roundIconButton(IconData icon,
      {required VoidCallback onPressed}) {
    final colors = FDColors.of(context);
    return FDPressable(
      onTap: onPressed,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: colors.fill),
            child: Icon(icon, size: 18, color: colors.label),
          ),
        ),
      ),
    );
  }

  /// Callback for the connect button.
  /// Connects to the selected peer.
  void onConnect() {
    var id = _idController.id;
    connect(context, id);
  }

  void onFocusChanged() {
    _idEmpty.value = _idEditingController.text.isEmpty;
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

  /// UI for software update.
  /// If _updateUrl] is not empty, shows a button to update the software.
  Widget _buildUpdateUI(String updateUrl) {
    if (updateUrl.isEmpty) {
      return const SizedBox(height: 0);
    }
    final colors = FDColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: FDGroupedCard(
        children: [
          FDListRow(
            title: translate('Download new version'),
            titleColor: colors.accent,
            leading: Icon(Icons.arrow_circle_up_outlined,
                size: 22, color: colors.accent),
            trailing: Icon(Icons.chevron_right,
                size: 20, color: colors.tertiaryLabel),
            onTap: () async {
              final url = updateUrl;
              // https://pub.dev/packages/url_launcher#configuration
              // https://developer.android.com/training/package-visibility/use-cases#open-urls-custom-tabs
              //
              // `await launchUrl(Uri.parse(url))` can also run if skip
              // 1. The following check
              // 2. `<action android:name="android.support.customtabs.action.CustomTabsService" />` in AndroidManifest.xml
              //
              // But it is better to add the check.
              await launchUrl(Uri.parse(url));
            },
          ),
        ],
      ),
    );
  }

  /// UI for the remote ID TextField.
  /// Search for a peer and connect to it if the id exists.
  Widget _buildRemoteIDTextField() {
    final colors = FDColors.of(context);
    final field = Container(
      height: 60,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 22, right: 8),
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
                    fieldViewBuilder: (BuildContext context,
                        TextEditingController fieldTextEditingController,
                        FocusNode fieldFocusNode,
                        VoidCallback onFieldSubmitted) {
                      updateTextAndPreserveSelection(
                          fieldTextEditingController, _idController.text);
                      return AutoSizeTextField(
                        controller: fieldTextEditingController,
                        focusNode: fieldFocusNode,
                        minFontSize: 18,
                        autocorrect: false,
                        enableSuggestions: false,
                        keyboardType: TextInputType.visiblePassword,
                        // keyboardType: TextInputType.number,
                        onChanged: (String text) {
                          _idController.id = text;
                        },
                        style: FDType.title2(context).copyWith(
                          fontFeatures: const [
                            FontFeature.tabularFigures()
                          ],
                        ),
                        decoration: InputDecoration(
                          hintText: translate('Remote ID'),
                          hintStyle: FDType.title2(context)
                              .copyWith(color: colors.tertiaryLabel),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        inputFormatters: [IDTextInputFormatter()],
                        onSubmitted: (_) {
                          onConnect();
                        },
                      );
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
                          child: Container(
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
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
                                      color: colors.cardElevated,
                                      child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxHeight: maxHeight,
                                            maxWidth: 360,
                                          ),
                                          child: _allPeersLoader
                                                      .peers.isEmpty &&
                                                  !_allPeersLoader.isPeersLoaded
                                              ? Container(
                                                  height: 80,
                                                  child: Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                  )))
                                              : ListView(
                                                  padding:
                                                      EdgeInsets.only(top: 5),
                                                  children: options
                                                      .map((peer) =>
                                                          AutocompletePeerTile(
                                                              onSelect: () =>
                                                                  onSelected(
                                                                      peer),
                                                              peer: peer))
                                                      .toList(),
                                                ))))));
                    },
                  ),
                ),
              ),
          Obx(() => Offstage(
                offstage: _idEmpty.value,
                child: IconButton(
                    onPressed: () {
                      setState(() {
                        _idController.clear();
                      });
                    },
                    icon: Icon(Icons.cancel,
                        size: 20, color: colors.tertiaryLabel)),
              )),
          const SizedBox(width: 6),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWebDesktop)
          getConnectionPageTitle(context, true)
              .marginOnly(bottom: 14, top: 8, left: 4)
        else
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Text(
              translate('Remote ID'),
              style: FDType.footnote(context)
                  .copyWith(color: colors.secondaryLabel),
            ),
          ),
        field,
        const SizedBox(height: 12),
        // The one prominent action on the screen: connect.
        FDPrimaryButton(
          label: translate('Connect'),
          icon: Icons.arrow_forward,
          expanded: true,
          onPressed: onConnect,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _uniLinksSubscription?.cancel();
    _idController.dispose();
    _idFocusNode.removeListener(onFocusChanged);
    _allPeersLoader.clear();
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
}
