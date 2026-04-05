import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChimeLogEntry extends Equatable {
  const ChimeLogEntry({required this.at, required this.name, required this.detail});

  final DateTime at;
  final String name;
  final String detail;

  @override
  List<Object?> get props => [at, name, detail];
}

/// Last 50 Chime-related bridge events with light de-duplication.
class ChimeEventLogCubit extends Cubit<List<ChimeLogEntry>> {
  ChimeEventLogCubit() : super(const []);

  String? _lastKey;
  DateTime? _lastAt;

  void record(String name, Object? payload) {
    final detail = _payloadToString(payload);
    final key = '$name|$detail';
    final now = DateTime.now();
    if (_lastKey == key && _lastAt != null && now.difference(_lastAt!) < const Duration(milliseconds: 120)) {
      return;
    }
    _lastKey = key;
    _lastAt = now;

    final entry = ChimeLogEntry(
      at: now,
      name: name,
      detail: detail,
    );
    final next = [...state, entry];
    while (next.length > 50) {
      next.removeAt(0);
    }
    emit(List<ChimeLogEntry>.unmodifiable(next));
  }

  void clear() {
    _lastKey = null;
    _lastAt = null;
    emit(const []);
  }

  static String _payloadToString(Object? payload) {
    if (payload == null) return '';
    if (payload is Map) {
      return payload.toString();
    }
    return payload.toString();
  }
}
