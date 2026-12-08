import 'package:flutter/foundation.dart';

import '../services/errors.dart';

import '../models/json.dart';

enum LoadState { idle, loading, loaded, error }

class AsyncView<T> extends ChangeNotifier {
  AsyncView();

  late T _data;
  LoadState _state = LoadState.idle;
  String? _error;
  Future<T> Function()? _task;

  set task(Future<T> Function() value) => _task = value;

  T get data => _data;
  LoadState get state => _state;
  String? get error => _error;
  bool get isLoading => _state == LoadState.loading;
  bool get isLoaded => _state == LoadState.loaded;
  bool get hasError => _state == LoadState.error;
  bool get isEmpty => _state == LoadState.loaded && _isEmpty(_data);

  Future<void> load([Future<T> Function()? task]) async {
    final t = task ?? _task;
    if (t == null) return;
    _task = t;
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _data = await t();
      _state = LoadState.loaded;
    } catch (e, st) {
      _state = LoadState.error;
      _error = _message(e);
      debugPrint('AsyncView failed: $e\n$st');
    }
    notifyListeners();
  }

  Future<void> refresh() => load();

  void update(T value) {
    _data = value;
    if (_state == LoadState.error) {
      _state = LoadState.loaded;
      _error = null;
    }
    notifyListeners();
  }

  void setError(String message) {
    _error = message;
    _state = LoadState.error;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    if (_state == LoadState.error) _state = LoadState.loaded;
    notifyListeners();
  }

  static String _message(Object error) => friendlyError(error);

  static bool _isEmpty(dynamic data) {
    if (data == null) return true;
    if (data is List) return data.isEmpty;
    if (data is String) return data.isEmpty;
    if (data is PageResult) return data.items.isEmpty;
    return false;
  }
}

class PagedView<T> extends AsyncView<PageResult<T>> {
  PagedView({this.pageSize = 20});

  final int pageSize;
  bool _loadingMore = false;
  bool get isLoadingMore => _loadingMore;

  Future<void> loadFirst(
    Future<PageResult<T>> Function(int page, int limit) fetch,
  ) {
    task = () => fetch(1, pageSize);
    return load();
  }

  Future<bool> loadMore(
    Future<PageResult<T>> Function(int page, int limit) fetch,
  ) async {
    if (_loadingMore) return false;
    final current = data;
    final next = current.nextPage;
    if (next == null) return false;
    _loadingMore = true;
    notifyListeners();
    try {
      final page = await fetch(next, pageSize);
      update(
        PageResult<T>(
          items: [...current.items, ...page.items],
          page: page.page,
          limit: page.limit,
          total: page.total,
          totalPages: page.totalPages,
        ),
      );
      return true;
    } catch (e) {
      setError(AsyncView._message(e));
      return false;
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }
}
