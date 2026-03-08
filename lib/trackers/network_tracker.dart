/// A single tracked network request.
class NetworkRequestRecord {
  /// Request URL.
  final String url;

  /// HTTP method (GET, POST, etc.).
  final String method;

  /// When the request was initiated.
  final DateTime startTime;

  DateTime? _endTime;
  int? _statusCode;

  NetworkRequestRecord._({
    required this.url,
    required this.method,
    required this.startTime,
  });

  /// When the request completed (null if still in-flight).
  DateTime? get endTime => _endTime;

  /// HTTP status code (null if still in-flight).
  int? get statusCode => _statusCode;

  /// Whether the request failed (status >= 400 or status 0 for errors).
  bool get isFailed =>
      _statusCode != null && (_statusCode == 0 || _statusCode! >= 400);

  /// Round-trip latency (null if still in-flight).
  Duration? get latency {
    if (_endTime == null) return null;
    return _endTime!.difference(startTime);
  }
}

/// Tracks network request performance.
///
/// Use [trackRequest] / [completeRequest] for manual tracking, or
/// [trackHttpCall] to wrap an async HTTP call.
///
/// Example with the `http` package:
/// ```dart
/// final response = await networkTracker.trackHttpCall(
///   'https://api.example.com/data',
///   () => http.get(Uri.parse('https://api.example.com/data')),
///   extractStatusCode: (r) => r.statusCode,
/// );
/// ```
///
/// Example with Dio:
/// ```dart
/// final response = await networkTracker.trackHttpCall(
///   'https://api.example.com/data',
///   () => dio.get('https://api.example.com/data'),
///   extractStatusCode: (r) => r.statusCode ?? 0,
/// );
/// ```
class NetworkTracker {
  final List<NetworkRequestRecord> _requests = <NetworkRequestRecord>[];

  /// Start tracking a new request. Returns the record to pass to
  /// [completeRequest] when the request finishes.
  NetworkRequestRecord trackRequest(String url, {String method = 'GET'}) {
    final record = NetworkRequestRecord._(
      url: url,
      method: method,
      startTime: DateTime.now(),
    );
    _requests.add(record);
    return record;
  }

  /// Mark a tracked request as complete.
  void completeRequest(
    NetworkRequestRecord record, {
    required int statusCode,
  }) {
    record._endTime = DateTime.now();
    record._statusCode = statusCode;
  }

  /// Convenience wrapper that tracks an asynchronous HTTP call.
  ///
  /// [extractStatusCode] converts the response object to a status code.
  /// If omitted, a successful call is recorded as 200.
  Future<T> trackHttpCall<T>(
    String url,
    Future<T> Function() call, {
    String method = 'GET',
    int Function(T response)? extractStatusCode,
  }) async {
    final record = trackRequest(url, method: method);
    try {
      final result = await call();
      final code =
          extractStatusCode != null ? extractStatusCode(result) : 200;
      completeRequest(record, statusCode: code);
      return result;
    } catch (_) {
      completeRequest(record, statusCode: 0);
      rethrow;
    }
  }

  /// Total number of tracked requests.
  int get totalRequests => _requests.length;

  /// Number of failed requests (status >= 400 or error).
  int get failedRequests => _requests.where((r) => r.isFailed).length;

  /// Average latency in milliseconds across completed requests.
  double get averageLatencyMs {
    final completed = _requests.where((r) => r.latency != null).toList();
    if (completed.isEmpty) return 0;
    final totalMs = completed.fold<double>(
      0,
      (sum, r) => sum + r.latency!.inMicroseconds / 1000.0,
    );
    return totalMs / completed.length;
  }

  /// Unmodifiable view of all tracked requests.
  List<NetworkRequestRecord> get requests =>
      List<NetworkRequestRecord>.unmodifiable(_requests);

  /// Clear all tracked requests.
  void reset() {
    _requests.clear();
  }
}
