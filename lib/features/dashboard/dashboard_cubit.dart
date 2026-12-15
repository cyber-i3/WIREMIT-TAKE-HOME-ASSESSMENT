import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/key_value_store.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

enum LoadStatus { loading, ready, failure }

@immutable
class DashboardState {
  const DashboardState({
    this.status = LoadStatus.loading,
    this.data,
    this.balanceHidden = false,
    this.loadedAt,
    this.refreshFailed = false,
  });

  final LoadStatus status;
  final DashboardData? data;
  final bool balanceHidden;
  final DateTime? loadedAt;

  /// Pull to refresh failed but we still have the old data to show.
  final bool refreshFailed;

  DashboardState copyWith({
    LoadStatus? status,
    DashboardData? data,
    bool? balanceHidden,
    DateTime? loadedAt,
    bool? refreshFailed,
  }) => DashboardState(
    status: status ?? this.status,
    data: data ?? this.data,
    balanceHidden: balanceHidden ?? this.balanceHidden,
    loadedAt: loadedAt ?? this.loadedAt,
    refreshFailed: refreshFailed ?? false,
  );
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository, this._store)
    : super(DashboardState(balanceHidden: _store.read(_hiddenKey) == 'true'));

  static const _hiddenKey = 'balance_hidden';

  final DashboardRepository _repository;
  final KeyValueStore _store;

  /// First load, and "Try again" from the error state. [started] is a load
  /// that's already running (the app starts one at launch).
  Future<void> load({Future<DashboardData>? started}) async {
    // Start from empty so the skeleton shows while loading.
    emit(DashboardState(balanceHidden: state.balanceHidden));
    try {
      final data = await (started ?? _repository.load());
      emit(
        state.copyWith(
          status: LoadStatus.ready,
          data: data,
          loadedAt: DateTime.now(),
        ),
      );
    } on DashboardLoadException {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  /// Pull to refresh: keeps showing the current data while it loads.
  Future<void> refresh() async {
    if (state.data == null) return load();
    try {
      final data = await _repository.load();
      emit(
        state.copyWith(
          status: LoadStatus.ready,
          data: data,
          loadedAt: DateTime.now(),
        ),
      );
    } on DashboardLoadException {
      emit(state.copyWith(refreshFailed: true));
    }
  }

  Future<void> toggleBalance() async {
    final hidden = !state.balanceHidden;
    emit(state.copyWith(balanceHidden: hidden));
    await _store.write(_hiddenKey, '$hidden');
  }
}
