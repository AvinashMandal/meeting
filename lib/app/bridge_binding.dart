import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meeting/bloc/chime_event_log_cubit.dart';
import 'package:meeting/bloc/session_phase_cubit.dart';
import 'package:meeting/method_channel_coordinator.dart';

/// Attaches native→Flutter bridge logging to Blocs for the widget subtree lifetime.
class BridgeBinding extends StatefulWidget {
  const BridgeBinding({super.key, required this.child});

  final Widget child;

  @override
  State<BridgeBinding> createState() => _BridgeBindingState();
}

class _BridgeBindingState extends State<BridgeBinding> {
  MethodChannelCoordinator? _coord;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _coord = context.read<MethodChannelCoordinator>();
      final log = context.read<ChimeEventLogCubit>();
      final phase = context.read<SessionPhaseCubit>();
      _coord!.attachBridgeListener((name, payload) {
        log.record(name, payload);
        phase.onNativeSignal(name, payload);
      });
    });
  }

  @override
  void dispose() {
    _coord?.attachBridgeListener(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
