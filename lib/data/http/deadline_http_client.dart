import 'dart:async';

import 'package:http/http.dart' as http;

/// Aborts the transport when a request (including its response body) times out.
class DeadlineHttpClient extends http.BaseClient {
  DeadlineHttpClient(this._inner, {required this.timeout});

  final http.Client _inner;
  final Duration timeout;
  final Set<Completer<void>> _requests = <Completer<void>>{};
  bool _closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (_closed) throw http.ClientException('Client is closed.', request.url);
    final Completer<void> abort = Completer<void>();
    _requests.add(abort);
    void cancel() {
      if (!abort.isCompleted) abort.complete();
    }

    final Timer timer = Timer(timeout, cancel);
    if (request case http.Abortable(
      abortTrigger: final Future<void> abortTrigger?,
    )) {
      unawaited(abortTrigger.then((_) => cancel()));
    }
    void finish() {
      timer.cancel();
      _requests.remove(abort);
    }

    try {
      final http.StreamedResponse response = await _inner.send(
        _AbortableRequest(request, abort.future),
      );
      Stream<List<int>> body() async* {
        try {
          yield* response.stream;
        } finally {
          finish();
        }
      }

      return http.StreamedResponse(
        body(),
        response.statusCode,
        contentLength: response.contentLength,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
      );
    } catch (_) {
      finish();
      rethrow;
    }
  }

  @override
  void close() {
    _closed = true;
    for (final Completer<void> abort in _requests) {
      if (!abort.isCompleted) abort.complete();
    }
    _inner.close();
  }
}

class _AbortableRequest extends http.BaseRequest with http.Abortable {
  _AbortableRequest(this._request, this.abortTrigger)
    : super(_request.method, _request.url) {
    headers.addAll(_request.headers);
    contentLength = _request.contentLength;
    followRedirects = _request.followRedirects;
    maxRedirects = _request.maxRedirects;
    persistentConnection = _request.persistentConnection;
  }

  final http.BaseRequest _request;
  @override
  final Future<void> abortTrigger;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return _request.finalize();
  }
}
