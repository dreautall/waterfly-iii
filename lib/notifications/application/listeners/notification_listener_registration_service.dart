typedef NotificationListenerEntryPoint = void Function();

abstract interface class NotificationListenerRegistrationGateway {
  bool get isSupported;

  Future<bool> isAccessGranted();

  Future<void> requestPermissionsIfDenied();

  Future<void> initialize(NotificationListenerEntryPoint callback);
}

class NotificationListenerRegistrationService {
  NotificationListenerRegistrationService({
    required NotificationListenerRegistrationGateway gateway,
    required NotificationListenerEntryPoint callback,
  }) : _gateway = gateway,
       _callback = callback;

  final NotificationListenerRegistrationGateway _gateway;
  final NotificationListenerEntryPoint _callback;

  Future<bool>? _registrationInProgress;

  Future<bool> ensureRegistered() {
    return _registrationInProgress ??= _register();
  }

  Future<bool> _register() async {
    try {
      if (!_gateway.isSupported) return false;
      await _gateway.initialize(_callback);
      return await _gateway.isAccessGranted();
    } finally {
      _registrationInProgress = null;
    }
  }
}
