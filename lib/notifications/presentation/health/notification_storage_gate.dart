import 'dart:typed_data';

import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:waterflyiii/animations.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_listener_status.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_configuration_service.dart';
import 'package:waterflyiii/notifications/presentation/health/controllers/notification_storage_controller.dart';
import 'package:waterflyiii/notifications/notification_feature_scope.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_dialog.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_menu_theme.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_page_header.dart';

class NotificationStorageGate extends StatefulWidget {
  const NotificationStorageGate({
    super.key,
    required this.builder,
    this.onRecovered,
    this.storageErrors = const <Object?>[],
  });
  final WidgetBuilder builder;
  final Future<void> Function()? onRecovered;
  final List<Object?> storageErrors;

  @override
  State<NotificationStorageGate> createState() =>
      _NotificationStorageGateState();
}

class _NotificationStorageGateState extends State<NotificationStorageGate> {
  final ScrollController _scrollController = ScrollController();
  NotificationStorageController? _controller;
  NotificationListenerStatus? _status;
  String? _actionError;
  bool _selecting = false;

  @override
  void initState() {
    super.initState();
    final NotificationFeatureScope? scope = context
        .read<NotificationFeatureScope?>();
    _controller = scope?.storageController;
    _controller?.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _controller == null) return;
      await _controller!.check();
      if (mounted) _reportStorageErrors();
      if (mounted) await _loadStatus();
    });
  }

  @override
  void didUpdateWidget(NotificationStorageGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    final List<Object> failures = widget.storageErrors
        .whereType<Object>()
        .where(
          (Object error) => !oldWidget.storageErrors.any(
            (Object? old) => identical(old, error),
          ),
        )
        .toList();
    if (failures.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reportStorageErrors(failures);
    });
  }

  void _reportStorageErrors([List<Object>? failures]) {
    for (final Object error
        in failures ?? widget.storageErrors.whereType<Object>()) {
      _controller?.reportFailure(error);
    }
  }

  Future<void> _loadStatus() async {
    try {
      final NotificationListenerStatus status = await context
          .read<NotificationFeatureScope>()
          .listenerStatusLoader
          .load();
      if (mounted) setState(() => _status = status);
    } catch (error, stackTrace) {
      Logger(
        'Notifications.StorageGate',
      ).warning('Could not load listener status.', error, stackTrace);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_changed);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final NotificationFeatureScope scope = context
        .read<NotificationFeatureScope>();
    await scope.definitionsViewModel.load();
    await scope.alertsViewModel.refresh();
    await scope.recentNotificationsViewModel.refresh();
    await scope.healthViewModel.retry();
    await widget.onRecovered?.call();
    await _loadStatus();
  }

  Future<void> _retry() async {
    setState(() => _actionError = null);
    await _controller!.check();
    if (mounted && _controller!.error == null) await _reload();
  }

  Future<void> _recover({required bool restore}) async {
    if (_selecting) return;
    setState(() {
      _selecting = true;
      _actionError = null;
    });
    try {
      NotificationProcessingBackup? backup;
      if (restore) {
        final Uint8List? bytes = await context
            .read<NotificationFeatureScope>()
            .backupFileGateway
            .pickArchive();
        if (bytes == null || !mounted) return;
        backup = const NotificationProcessingConfigurationService().readBackup(
          bytes,
        );
      }
      if (!mounted) return;
      final S strings = S.of(context);
      final bool confirmed =
          await showNotificationDialog<bool>(
            context: context,
            builder: (BuildContext context) => AlertDialog(
              title: Text(
                restore
                    ? strings.notificationStorageRestore
                    : strings.notificationStorageFresh,
              ),
              content: Text(strings.notificationStorageConfirm),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    MaterialLocalizations.of(context).cancelButtonLabel,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    restore
                        ? strings.notificationStorageRestore
                        : strings.notificationStorageFresh,
                  ),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirmed || !mounted) return;
      await _controller!.recover(backup);
      if (mounted && _controller!.error == null) await _reload();
    } catch (error, stackTrace) {
      Logger(
        'Notifications.StorageGate',
      ).warning('Could not restore notification setup.', error, stackTrace);
      if (mounted) {
        setState(
          () => _actionError = S.of(context).notificationStorageRestoreFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _selecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotificationStorageController? controller = _controller;
    if (controller == null) return widget.builder(context);
    final S strings = S.of(context);
    final bool busy = controller.busy || _selecting;
    if (!controller.checked) {
      return NotificationMenuTheme(
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: NotificationPageHeader(
            scrollController: _scrollController,
            title: Text(strings.notificationStorageTitle),
          ),
          body: Padding(
            padding: EdgeInsets.only(
              top: NotificationPageHeader.bodyTopInset(context),
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    }
    if (controller.error == null) return widget.builder(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !busy,
      child: NotificationMenuTheme(
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: NotificationPageHeader(
            scrollController: _scrollController,
            title: Text(strings.notificationStorageTitle),
            leading: busy ? const SizedBox.shrink() : null,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(
                  24,
                  NotificationPageHeader.bodyTopInset(context) + 24,
                  24,
                  NotificationPageHeader.bodyBottomInset(context, spacing: 24),
                ),
                shrinkWrap: true,
                children: <Widget>[
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: colors.tertiaryContainer,
                    child: Icon(
                      Icons.storage_rounded,
                      size: 44,
                      color: colors.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    strings.notificationStorageUnavailable,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.notificationStorageDescription,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (_status != null) ...<Widget>[
                            _statusRow(
                              _status!.servicePermission
                                  ? Icons.check_circle_outline
                                  : Icons.info_outline,
                              _status!.servicePermission
                                  ? strings.notificationStorageAccessEnabled
                                  : strings.notificationStorageAccessDisabled,
                            ),
                            Divider(height: 24, color: colors.outlineVariant),
                            _statusRow(
                              Icons.sensors,
                              _status!.processorReady
                                  ? strings.notificationStorageProcessorReady
                                  : strings
                                        .notificationStorageProcessorUnverified,
                            ),
                            Divider(height: 24, color: colors.outlineVariant),
                          ],
                          _statusRow(
                            Icons.pause_circle_outline,
                            strings.notificationStoragePaused,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(strings.notificationStorageOptions),
                  if (_actionError != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(_actionError!, style: TextStyle(color: colors.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: busy ? null : _retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(strings.notificationStorageRetry),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _recover(restore: true),
                    icon: const Icon(Icons.restore),
                    label: Text(strings.notificationStorageRestore),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _recover(restore: false),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(strings.notificationStorageFresh),
                  ),
                  if (controller.busy)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _statusRow(
                        Icons.shield_outlined,
                        strings.notificationStorageUnaffected,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.data_object_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      expansionAnimationStyle: const AnimationStyle(
                        duration: animDurationStandard,
                        curve: animCurveStandard,
                      ),
                      title: Text(
                        strings.notificationStorageDetails,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: <Widget>[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SelectableText(
                            strings.notificationStorageDiagnostic(
                              'database_open_failed',
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontFamily: 'monospace',
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusRow(IconData icon, String label) => Row(
    children: <Widget>[
      Icon(icon, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Text(label)),
    ],
  );
}
