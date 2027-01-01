import 'package:http/http.dart' as http;

/// Runs [body] with every `http.get`/`post`/... inside it going through one
/// client, so a sync's hundreds of requests reuse the same connections
/// instead of opening one each.
Future<T> withSharedHttpClient<T>(Future<T> Function() body) async {
  final inner = http.Client();
  try {
    return await http.runWithClient(body, () => _SharedClient(inner));
  } finally {
    inner.close();
  }
}

class _SharedClient extends http.BaseClient {
  _SharedClient(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request);

  /// The top-level functions close their client after each request.
  @override
  void close() {}
}
