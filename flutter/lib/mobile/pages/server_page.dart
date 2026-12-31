import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:filidesk/design/filidesk_design.dart';
import 'package:filidesk/desktop/pages/desktop_home_page.dart';
import 'package:filidesk/mobile/widgets/dialog.dart';
import 'package:filidesk/models/chat_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../common.dart';
import '../../common/widgets/dialog.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../../models/server_model.dart';
import '../../utils/android_documents.dart';
import 'home_page.dart';

class ServerPage extends StatefulWidget implements PageShape {
  @override
  final title = translate("Share screen");

  @override
  final icon = const Icon(Icons.mobile_screen_share);

  @override
  final appBarActions = (!bind.isDisableSettings() &&
          bind.mainGetBuildinOption(key: kOptionHideSecuritySetting) != 'Y')
      ? [_DropDownAction()]
      : [];

  ServerPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ServerPageState();
}

class _DropDownAction extends StatelessWidget {
  _DropDownAction();

  // should only have one action
  final actions = [
    PopupMenuButton<String>(
        tooltip: "",
        icon: const Icon(Icons.more_vert),
        itemBuilder: (context) {
          listTile(String text, bool checked) {
            return ListTile(
                title: Text(translate(text)),
                trailing: Icon(
                  Icons.check,
                  color: checked ? FDColors.of(context).accent : Colors.transparent,
                ));
          }

          final approveMode = gFFI.serverModel.approveMode;
          final verificationMethod = gFFI.serverModel.verificationMethod;
          final showPasswordOption = approveMode != 'click';
          final isApproveModeFixed = isOptionFixed(kOptionApproveMode);
          final isNumericOneTimePasswordFixed =
              isOptionFixed(kOptionAllowNumericOneTimePassword);
          final isAllowNumericOneTimePassword =
              gFFI.serverModel.allowNumericOneTimePassword;
          return [
            if (!isChangeIdDisabled())
              PopupMenuItem(
                enabled: gFFI.serverModel.connectStatus > 0,
                value: "changeID",
                child: Text(translate("Change ID")),
              ),
            if (!isChangeIdDisabled()) const PopupMenuDivider(),
            PopupMenuItem(
              value: 'AcceptSessionsViaPassword',
              child: listTile(
                  'Accept sessions via password', approveMode == 'password'),
              enabled: !isApproveModeFixed,
            ),
            PopupMenuItem(
              value: 'AcceptSessionsViaClick',
              child:
                  listTile('Accept sessions via click', approveMode == 'click'),
              enabled: !isApproveModeFixed,
            ),
            PopupMenuItem(
              value: "AcceptSessionsViaBoth",
              child: listTile("Accept sessions via both",
                  approveMode != 'password' && approveMode != 'click'),
              enabled: !isApproveModeFixed,
            ),
            if (showPasswordOption) const PopupMenuDivider(),
            if (showPasswordOption &&
                verificationMethod != kUseTemporaryPassword &&
                !isChangePermanentPasswordDisabled())
              PopupMenuItem(
                value: "setPermanentPassword",
                child: Text(translate("Set permanent password")),
              ),
            if (showPasswordOption &&
                verificationMethod != kUsePermanentPassword)
              PopupMenuItem(
                value: "setTemporaryPasswordLength",
                child: Text(translate("One-time password length")),
              ),
            if (showPasswordOption &&
                verificationMethod != kUsePermanentPassword)
              PopupMenuItem(
                value: "allowNumericOneTimePassword",
                child: listTile(translate("Numeric one-time password"),
                    isAllowNumericOneTimePassword),
                enabled: !isNumericOneTimePasswordFixed,
              ),
            if (showPasswordOption) const PopupMenuDivider(),
            if (showPasswordOption)
              PopupMenuItem(
                value: kUseTemporaryPassword,
                child: listTile('Use one-time password',
                    verificationMethod == kUseTemporaryPassword),
              ),
            if (showPasswordOption)
              PopupMenuItem(
                value: kUsePermanentPassword,
                child: listTile('Use permanent password',
                    verificationMethod == kUsePermanentPassword),
              ),
            if (showPasswordOption)
              PopupMenuItem(
                value: kUseBothPasswords,
                child: listTile(
                    'Use both passwords',
                    verificationMethod != kUseTemporaryPassword &&
                        verificationMethod != kUsePermanentPassword),
              ),
          ];
        },
        onSelected: (value) async {
          if (value == "changeID") {
            changeIdDialog();
          } else if (value == "setPermanentPassword") {
            setPasswordDialog();
          } else if (value == "setTemporaryPasswordLength") {
            setTemporaryPasswordLengthDialog(gFFI.dialogManager);
          } else if (value == "allowNumericOneTimePassword") {
            gFFI.serverModel.switchAllowNumericOneTimePassword();
            gFFI.serverModel.updatePasswordModel();
          } else if (value == kUsePermanentPassword ||
              value == kUseTemporaryPassword ||
              value == kUseBothPasswords) {
            callback() {
              bind.mainSetOption(key: kOptionVerificationMethod, value: value);
              gFFI.serverModel.updatePasswordModel();
            }

            if (value == kUsePermanentPassword &&
                (await bind.mainGetCommon(key: "permanent-password-set")) !=
                    "true") {
              if (isChangePermanentPasswordDisabled()) {
                callback();
                return;
              }
              setPasswordDialog(notEmptyCallback: callback);
            } else {
              callback();
            }
          } else if (value.startsWith("AcceptSessionsVia")) {
            value = value.substring("AcceptSessionsVia".length);
            if (value == "Password") {
              gFFI.serverModel.setApproveMode('password');
            } else if (value == "Click") {
              gFFI.serverModel.setApproveMode('click');
            } else {
              gFFI.serverModel.setApproveMode(defaultOptionApproveMode);
            }
          }
        })
  ];

  @override
  Widget build(BuildContext context) {
    return actions[0];
  }
}

class _ServerPageState extends State<ServerPage> {
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _updateTimer = periodic_immediate(const Duration(seconds: 3), () async {
      await gFFI.serverModel.fetchID();
    });
    gFFI.serverModel.checkAndroidPermission();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    checkService();
    return ChangeNotifierProvider.value(
        value: gFFI.serverModel,
        child: Consumer<ServerModel>(
            builder: (context, serverModel, child) => SingleChildScrollView(
                  controller: gFFI.serverModel.controller,
                  // 104 bottom clearance: content scrolls under the shell's
                  // floating glass tab bar.
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      buildPresetPasswordWarningMobile(),
                      gFFI.serverModel.isStart
                          ? ServerInfo()
                          : ServiceNotRunningNotification(),
                      const ConnectionManager(),
                      const SizedBox(height: 28),
                      const PermissionChecker(),
                    ],
                  ),
                )));
  }
}

void checkService() async {
  gFFI.invokeMethod("check_service");
}

class ServiceNotRunningNotification extends StatelessWidget {
  ServiceNotRunningNotification({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final serverModel = Provider.of<ServerModel>(context);

    return PaddingCard(
        title: translate("Service is not running"),
        titleIcon: Icon(Icons.warning_amber_sharp, color: colors.orange),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(translate("android_start_service_tip"),
                    style: FDType.subhead(context)
                        .copyWith(color: colors.secondaryLabel))
                .marginOnly(bottom: 16),
            FDPrimaryButton(
                icon: Icons.play_arrow,
                expanded: true,
                onPressed: () {
                  if (gFFI.userModel.userName.value.isEmpty &&
                      bind.mainGetLocalOption(key: "show-scam-warning") !=
                          "N") {
                    showScamWarning(context, serverModel);
                  } else {
                    serverModel.toggleService();
                  }
                },
                label: translate("Start service"))
          ],
        ));
  }
}

class ScamWarningDialog extends StatefulWidget {
  final ServerModel serverModel;

  ScamWarningDialog({required this.serverModel});

  @override
  ScamWarningDialogState createState() => ScamWarningDialogState();
}

class ScamWarningDialogState extends State<ScamWarningDialog> {
  int _countdown = bind.isCustomClient() ? 0 : 12;
  bool show_warning = false;
  late Timer _timer;
  late ServerModel _serverModel;

  @override
  void initState() {
    super.initState();
    _serverModel = widget.serverModel;
    startCountdown();
  }

  void startCountdown() {
    const oneSecond = Duration(seconds: 1);
    _timer = Timer.periodic(oneSecond, (timer) {
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final isButtonLocked = _countdown > 0;

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: colors.fill),
                child: Icon(Icons.warning_amber_sharp,
                    color: colors.orange, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              translate("Warning"),
              textAlign: TextAlign.center,
              style: FDType.title2(context),
            ),
            const SizedBox(height: 20),
            Center(
              child: Image.asset(
                'assets/scam.png',
                width: 180,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              translate("scam_title"),
              textAlign: TextAlign.center,
              style: FDType.title3(context),
            ),
            const SizedBox(height: 12),
            Text(
              "${translate("scam_text1")}\n\n${translate("scam_text2")}\n",
              style: FDType.subhead(context)
                  .copyWith(color: colors.secondaryLabel, height: 1.45),
            ),
            Row(
              children: <Widget>[
                Checkbox(
                  value: show_warning,
                  onChanged: (value) {
                    setState(() {
                      show_warning = value!;
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    translate("Don't show again"),
                    style: FDType.body(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _CapsuleActionButton(
                    background: colors.fill,
                    foreground: colors.accent,
                    label: translate("Decline"),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FDPrimaryButton(
                    expanded: true,
                    label: isButtonLocked
                        ? "${translate("I Agree")} (${_countdown}s)"
                        : translate("I Agree"),
                    onPressed: isButtonLocked
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            _serverModel.toggleService();
                            if (show_warning) {
                              bind.mainSetLocalOption(
                                  key: "show-scam-warning", value: "N");
                            }
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ServerInfo extends StatelessWidget {
  final model = gFFI.serverModel;
  final emptyController = TextEditingController(text: "-");

  ServerInfo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final serverModel = Provider.of<ServerModel>(context);

    void copyToClipboard(String value) {
      Clipboard.setData(ClipboardData(text: value));
      showToast(translate('Copied'));
    }

    final showOneTime = serverModel.approveMode != 'click' &&
        serverModel.verificationMethod != kUsePermanentPassword;
    return FDGroupedCard(
      header: translate('Your Device'),
      children: [
        _deviceValueRow(
          context,
          label: translate('ID'),
          value: model.serverId.value.text,
          actions: [
            _FillCircleButton(Icons.copy_outlined,
                onPressed: () =>
                    copyToClipboard(model.serverId.value.text.trim())),
          ],
        ),
        _deviceValueRow(
          context,
          label: translate('One-time Password'),
          value: !showOneTime ? '-' : model.serverPasswd.value.text,
          actions: !showOneTime
              ? const []
              : [
                  _FillCircleButton(Icons.refresh,
                      onPressed: () => bind.mainUpdateTemporaryPassword()),
                  _FillCircleButton(Icons.copy_outlined,
                      onPressed: () => copyToClipboard(
                          model.serverPasswd.value.text.trim())),
                ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _StatusPill(
              color: serverModel.connectStatus > 0
                  ? colors.green
                  : serverModel.connectStatus == 0
                      ? colors.orange
                      : colors.red,
              label: translate(serverModel.connectStatus > 0
                  ? 'Ready'
                  : serverModel.connectStatus == 0
                      ? 'connecting_status'
                      : 'not_ready_status'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _deviceValueRow(
    BuildContext context, {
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
}

/// Fill-circle icon button: 44 touch target, 38 disc — same control as the
/// connection page's this-device card.
class _FillCircleButton extends StatelessWidget {
  const _FillCircleButton(this.icon, {required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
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
}

/// Status capsule: semantic dot + quiet label on fill.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colors.fill,
        borderRadius: BorderRadius.circular(FDRadius.capsule),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: FDType.subhead(context)
                  .copyWith(color: colors.secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class PermissionChecker extends StatefulWidget {
  const PermissionChecker({Key? key}) : super(key: key);

  @override
  State<PermissionChecker> createState() => _PermissionCheckerState();
}

class _PermissionCheckerState extends State<PermissionChecker> {
  static const _folderOptionIndent = 16.0;

  Future<void> _selectFolder() async {
    try {
      final workspace = await gFFI.dialogManager.show<bool>(
          (_, close, __) => CustomAlertDialog(
                title: Text(translate('Change Path')),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  ListTile(
                    title: Text(translate('FiliDesk storage')),
                    onTap: () => close(true),
                  ),
                  ListTile(
                    title: Text('${translate('Other folders')}…'),
                    onTap: () => close(false),
                  ),
                ]),
              ),
          backDismiss: true,
          clickMaskDismiss: true);
      if (workspace == null) return;
      if (workspace) {
        showToast(await AndroidDocuments.workspace(share: true));
        await bind.setLocalFlutterOption(
            k: 'android-file-transfer-folder-setup', v: 'Y');
        return;
      }
      final selected = await AndroidDocuments.selectFolder(share: true);
      if (selected != null) {
        await bind.setLocalFlutterOption(
            k: 'android-file-transfer-folder-setup', v: 'Y');
        showToast(AndroidDocuments.displayPath(selected['path'] as String));
      }
    } catch (error) {
      showToast(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final serverModel = Provider.of<ServerModel>(context);
    final hasAudioPermission = androidVersion >= 30;
    final hideStopService = isAndroid &&
        bind.mainGetBuildinOption(key: kOptionHideStopService) == 'Y';
    final allowPermChangeInAcceptWindow = option2bool(
        kOptionEnablePermChangeInAcceptWindow,
        bind.mainGetBuildinOption(
          key: kOptionEnablePermChangeInAcceptWindow,
        ));
    final permissionChangeLocked = isAndroid &&
        serverModel.clients.any((c) => !c.disconnected) &&
        !allowPermChangeInAcceptWindow;
    final colors = FDColors.of(context);
    return FDGroupedCard(
        header: translate("Permissions"),
        children: [
          if (serverModel.mediaOk && !hideStopService)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: _CapsuleActionButton(
                  background: colors.red,
                  foreground: Colors.white,
                  icon: Icons.stop,
                  onPressed: serverModel.toggleService,
                  label: translate("Stop service")),
            ),
          if (!hideStopService || !serverModel.mediaOk)
            PermissionRow(
                translate("Screen Capture"),
                serverModel.mediaOk,
                !serverModel.mediaOk &&
                        gFFI.userModel.userName.value.isEmpty &&
                        bind.mainGetLocalOption(key: "show-scam-warning") != "N"
                    ? () => showScamWarning(context, serverModel)
                    : serverModel.toggleService),
          PermissionRow(
            translate("Input Control"),
            serverModel.inputOk,
            serverModel.toggleInput,
          ),
          PermissionRow(
            translate("Transfer file"),
            serverModel.fileOk,
            serverModel.toggleFile,
            enabled: !permissionChangeLocked,
          ),
          if (isAndroid &&
              !bind.isDisableSettings() &&
              !bind.isOutgoingOnly() &&
              bind.mainGetBuildinOption(key: kOptionHideSecuritySetting) != 'Y')
            ListTile(
              contentPadding: const EdgeInsetsDirectional.only(
                  start: _folderOptionIndent, end: 16),
              title: Text(translate('Change Path'),
                  style: FDType.body(context)),
              trailing: Icon(Icons.chevron_right,
                  size: 20, color: colors.tertiaryLabel),
              enabled: !permissionChangeLocked,
              onTap: _selectFolder,
            ),
          if (hasAudioPermission)
            PermissionRow(translate("Audio Capture"), serverModel.audioOk,
                serverModel.toggleAudio,
                enabled: !permissionChangeLocked)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(children: [
                Icon(Icons.info_outline,
                        size: 20, color: colors.secondaryLabel)
                    .marginOnly(right: 12),
                Expanded(
                    child: Text(
                  translate("android_version_audio_tip"),
                  style: FDType.footnote(context)
                      .copyWith(color: colors.secondaryLabel),
                ))
              ]),
            ),
          PermissionRow(
            translate("Enable clipboard"),
            serverModel.clipboardOk,
            serverModel.toggleClipboard,
            enabled: !permissionChangeLocked,
          ),
        ]);
  }
}

class PermissionRow extends StatelessWidget {
  const PermissionRow(this.name, this.isOk, this.onPressed,
      {Key? key, this.enabled = true})
      : super(key: key);

  final String name;
  final bool isOk;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Text(name, style: FDType.body(context)),
        value: isOk,
        onChanged: enabled
            ? (bool value) {
                onPressed();
              }
            : null);
  }
}

class ConnectionManager extends StatelessWidget {
  const ConnectionManager({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final serverModel = Provider.of<ServerModel>(context);
    return Column(
        children: serverModel.clients
            .map((client) => Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: PaddingCard(
                      title: translate(client.isFileTransfer
                          ? "Transfer file"
                          : client.type_() == ClientType.portForward
                              ? "TCP tunneling"
                              : "Share screen"),
                      titleIcon: Icon(
                          client.isFileTransfer
                              ? Icons.folder_outlined
                              : client.type_() == ClientType.portForward
                                  ? Icons.forward_outlined
                                  : Icons.mobile_screen_share,
                          color: colors.secondaryLabel),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: ClientInfo(client)),
                                if (!client.isFileTransfer &&
                                    client.authorized)
                                  IconButton(
                                      style: IconButton.styleFrom(
                                          backgroundColor: colors.fill),
                                      onPressed: () {
                                        gFFI.chatModel.changeCurrentKey(
                                            MessageKey(
                                                client.peerId, client.id));
                                        final bar =
                                            navigationBarKey.currentWidget;
                                        if (bar != null) {
                                          bar as BottomNavigationBar;
                                          bar.onTap!(1);
                                        }
                                      },
                                      icon: unreadTopRightBuilder(
                                          client.unreadChatMessageCount,
                                          icon: Icon(Icons.chat_outlined,
                                              size: 20, color: colors.label)))
                              ],
                            ),
                            if (!client.authorized)
                              Text(
                                translate("android_new_connection_tip"),
                                style: FDType.subhead(context).copyWith(
                                    color: colors.secondaryLabel),
                              ).marginOnly(top: 4, bottom: 16),
                            client.authorized
                                ? _buildDisconnectButton(context, client)
                                : _buildNewConnectionHint(
                                    context, serverModel, client),
                            if (client.incomingVoiceCall &&
                                !client.inVoiceCall)
                              ..._buildNewVoiceCallHint(
                                  context, serverModel, client),
                          ])),
                ))
            .toList());
  }

  Widget _buildDisconnectButton(BuildContext context, Client client) {
    final colors = FDColors.of(context);
    final disconnectButton = _CapsuleActionButton(
      background: colors.red,
      foreground: Colors.white,
      icon: Icons.close,
      onPressed: () {
        bind.cmCloseConnection(connId: client.id);
        gFFI.invokeMethod("cancel_notification", client.id);
      },
      label: translate("Disconnect"),
    );
    if (!client.inVoiceCall) {
      return disconnectButton;
    }
    return Row(
      children: [
        Expanded(
          child: _CapsuleActionButton(
            background: colors.fill,
            foreground: colors.red,
            icon: Icons.phone,
            label: translate("Stop"),
            onPressed: () {
              bind.cmCloseVoiceCall(id: client.id);
              gFFI.invokeMethod("cancel_notification", client.id);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: disconnectButton),
      ],
    );
  }

  Widget _buildNewConnectionHint(
      BuildContext context, ServerModel serverModel, Client client) {
    return Row(children: [
      Expanded(
        child: _CapsuleActionButton(
            background: FDColors.of(context).fill,
            foreground: FDColors.of(context).accent,
            label: translate("Dismiss"),
            onPressed: () {
              serverModel.sendLoginResponse(client, false);
            }),
      ),
      if (serverModel.approveMode != 'password') ...[
        const SizedBox(width: 12),
        Expanded(
          child: FDPrimaryButton(
              expanded: true,
              icon: Icons.check,
              label: translate("Accept"),
              onPressed: () {
                serverModel.sendLoginResponse(client, true);
              }),
        ),
      ],
    ]);
  }

  List<Widget> _buildNewVoiceCallHint(
      BuildContext context, ServerModel serverModel, Client client) {
    final colors = FDColors.of(context);
    return [
      Text(
        translate("android_new_voice_call_tip"),
        style: FDType.subhead(context)
            .copyWith(color: colors.secondaryLabel),
      ).marginOnly(top: 16, bottom: 16),
      Row(children: [
        Expanded(
          child: _CapsuleActionButton(
              background: colors.fill,
              foreground: colors.accent,
              label: translate("Dismiss"),
              onPressed: () {
                serverModel.handleVoiceCall(client, false);
              }),
        ),
        if (serverModel.approveMode != 'password') ...[
          const SizedBox(width: 12),
          Expanded(
            child: FDPrimaryButton(
                expanded: true,
                icon: Icons.check,
                label: translate("Accept"),
                onPressed: () {
                  serverModel.handleVoiceCall(client, true);
                }),
          ),
        ],
      ])
    ];
  }
}

/// Full-width capsule for destructive actions, where FDPrimaryButton's
/// accent would say the wrong thing.
class _CapsuleActionButton extends StatelessWidget {
  const _CapsuleActionButton({
    required this.background,
    required this.foreground,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final Color background;
  final Color foreground;
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      child: FDPressable(
        onTap: onPressed,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(FDRadius.capsule),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.headline(context).copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grouped card with an icon in its footnote header — FDGroupedCard's
/// composition, for sections whose header carries a glyph.
class PaddingCard extends StatelessWidget {
  const PaddingCard({Key? key, required this.child, this.title, this.titleIcon})
      : super(key: key);

  final String? title;
  final Icon? titleIcon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                if (titleIcon != null) ...[
                  IconTheme(
                    data: IconThemeData(size: 16, color: colors.secondaryLabel),
                    child: titleIcon!,
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(title!,
                      style: FDType.footnote(context)
                          .copyWith(color: colors.secondaryLabel)),
                ),
              ],
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(FDRadius.card),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FDRadius.card),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

class ClientInfo extends StatelessWidget {
  final Client client;
  ClientInfo(this.client);

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Row(
      children: [
        _buildAvatar(context),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(client.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.headline(context)),
              const SizedBox(height: 2),
              Text(client.peerId,
                  style: FDType.footnote(context).copyWith(
                      color: colors.secondaryLabel,
                      fontFeatures: const [FontFeature.tabularFigures()])),
              if (client.portForward.isNotEmpty)
                Text("${translate('TCP tunneling')}: ${client.portForward}",
                    style: FDType.footnote(context)
                        .copyWith(color: colors.secondaryLabel)),
            ]))
      ],
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final colors = FDColors.of(context);
    final fallback = CircleAvatar(
      radius: 22,
      backgroundColor: colors.fill,
      child: Text(client.name.isNotEmpty ? client.name[0] : '?',
          style: FDType.headline(context)),
    );
    return buildAvatarWidget(
          avatar: client.avatar,
          size: 44,
          fallback: fallback,
        ) ??
        fallback;
  }
}

void androidChannelInit() {
  gFFI.setMethodCallHandler((method, arguments) {
    debugPrint("flutter got android msg,$method,$arguments");
    try {
      switch (method) {
        case "start_capture":
          {
            gFFI.dialogManager.dismissAll();
            gFFI.serverModel.updateClientState();
            break;
          }
        case "on_state_changed":
          {
            var name = arguments["name"] as String;
            var value = arguments["value"] as String == "true";
            debugPrint("from jvm:on_state_changed,$name:$value");
            gFFI.serverModel.changeStatue(name, value);
            break;
          }
        case "on_android_permission_result":
          {
            var type = arguments["type"] as String;
            var result = arguments["result"] as bool;
            AndroidPermissionManager.complete(type, result);
            break;
          }
        case "on_media_projection_canceled":
          {
            gFFI.serverModel.stopService();
            break;
          }
        case "msgbox":
          {
            var type = arguments["type"] as String;
            var title = arguments["title"] as String;
            var text = arguments["text"] as String;
            var link = (arguments["link"] ?? '') as String;
            msgBox(gFFI.sessionId, type, title, text, link, gFFI.dialogManager);
            break;
          }
        case "stop_service":
          {
            print(
                "stop_service by kotlin, isStart:${gFFI.serverModel.isStart}");
            if (gFFI.serverModel.isStart) {
              gFFI.serverModel.stopService();
            }
            break;
          }
      }
    } catch (e) {
      debugPrintStack(label: "MethodCallHandler err:$e");
    }
    return "";
  });
}

void showScamWarning(BuildContext context, ServerModel serverModel) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return ScamWarningDialog(serverModel: serverModel);
    },
  );
}
