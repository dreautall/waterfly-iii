import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_configuration_service.dart';

class NotificationStorageController extends ChangeNotifier {
  NotificationStorageController({
    required Future<void> Function() probe,
    required Future<void> Function(NotificationProcessingBackup? backup)
    recover,
    bool Function(Object)? isStorageFailure,
  }) : _probe = probe,
       _recover = recover,
       _isStorageFailure = isStorageFailure;

  final Future<void> Function() _probe;
  final Future<void> Function(NotificationProcessingBackup?) _recover;
  final bool Function(Object)? _isStorageFailure;
  int _failureGeneration = 0;
  static final Logger _log = Logger('Notifications.StorageAvailability');
  Object? error;
  bool checked = false;
  bool busy = false;

  void reportFailure(Object failure) {
    if (_isStorageFailure?.call(failure) != true) return;
    _failureGeneration++;
    error = failure;
    checked = true;
    _log.severe('Notification storage operation failed.', failure);
    notifyListeners();
  }

  Future<void> check() => _run(_probe);

  Future<void> recover(NotificationProcessingBackup? backup) => _run(() async {
    await _recover(backup);
    await _probe();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    final int failureGeneration = _failureGeneration;
    notifyListeners();
    try {
      await action();
      if (failureGeneration == _failureGeneration) error = null;
    } catch (failure, stackTrace) {
      error = failure;
      _log.severe('Notification storage is unavailable.', failure, stackTrace);
    } finally {
      checked = true;
      busy = false;
      notifyListeners();
    }
  }
}
