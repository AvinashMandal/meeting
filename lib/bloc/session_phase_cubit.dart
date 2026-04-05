import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum MeetingConnectionPhase {
  idle,
  joining,
  connected,
  reconnecting,
  disconnected,
  failed,
}

class SessionPhaseState extends Equatable {
  const SessionPhaseState({
    required this.phase,
    this.networkHint = '',
    this.reconnectAttempts = 0,
    this.lastError = '',
  });

  final MeetingConnectionPhase phase;
  final String networkHint;
  final int reconnectAttempts;
  final String lastError;

  SessionPhaseState copyWith({
    MeetingConnectionPhase? phase,
    String? networkHint,
    int? reconnectAttempts,
    String? lastError,
  }) {
    return SessionPhaseState(
      phase: phase ?? this.phase,
      networkHint: networkHint ?? this.networkHint,
      reconnectAttempts: reconnectAttempts ?? this.reconnectAttempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  List<Object?> get props => [phase, networkHint, reconnectAttempts, lastError];
}

class SessionPhaseCubit extends Cubit<SessionPhaseState> {
  SessionPhaseCubit() : super(const SessionPhaseState(phase: MeetingConnectionPhase.idle));

  void startJoining() {
    emit(
      state.copyWith(
        phase: MeetingConnectionPhase.joining,
        lastError: '',
        networkHint: 'Joining…',
      ),
    );
  }

  void markConnected() {
    emit(
      state.copyWith(
        phase: MeetingConnectionPhase.connected,
        networkHint: 'Connected',
        reconnectAttempts: 0,
      ),
    );
  }

  void markDisconnected({String reason = ''}) {
    emit(
      state.copyWith(
        phase: MeetingConnectionPhase.disconnected,
        networkHint: reason.isEmpty ? 'Disconnected' : reason,
      ),
    );
  }

  void markFailed(String message) {
    emit(
      state.copyWith(
        phase: MeetingConnectionPhase.failed,
        lastError: message,
        networkHint: 'Failed',
      ),
    );
  }

  /// Maps native bridge method names to coarse lifecycle / resilience hints.
  void onNativeSignal(String name, Object? _) {
    switch (name) {
      case 'audioSessionStartedConnecting':
        emit(
          state.copyWith(
            phase: MeetingConnectionPhase.reconnecting,
            networkHint: 'Reconnecting audio…',
            reconnectAttempts: state.reconnectAttempts + 1,
          ),
        );
        return;
      case 'audioSessionStarted':
        emit(
          state.copyWith(
            phase: MeetingConnectionPhase.connected,
            networkHint: 'Audio session active',
          ),
        );
        return;
      case 'connectionBecamePoor':
        emit(state.copyWith(networkHint: 'Network quality: poor'));
        return;
      case 'connectionRecovered':
        emit(state.copyWith(networkHint: 'Network quality: recovered', phase: MeetingConnectionPhase.connected));
        return;
      case 'audioSessionDidDrop':
        emit(
          state.copyWith(
            phase: MeetingConnectionPhase.reconnecting,
            networkHint: 'Session dropped — attempting recovery',
            reconnectAttempts: state.reconnectAttempts + 1,
          ),
        );
        return;
      case 'audioSessionDidStop':
        emit(
          state.copyWith(
            phase: MeetingConnectionPhase.disconnected,
            networkHint: 'Audio session stopped',
          ),
        );
        return;
      default:
        return;
    }
  }

  void reset() {
    emit(const SessionPhaseState(phase: MeetingConnectionPhase.idle));
  }
}
