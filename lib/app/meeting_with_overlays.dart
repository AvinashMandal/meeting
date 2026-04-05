import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meeting/bloc/chime_event_log_cubit.dart';
import 'package:meeting/bloc/session_phase_cubit.dart';

/// Wraps the AWS demo meeting UI with reconnect banner + quick diagnostics / log access.
class MeetingWithOverlays extends StatelessWidget {
  const MeetingWithOverlays({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: BlocBuilder<SessionPhaseCubit, SessionPhaseState>(
              builder: (context, s) {
                if (s.phase == MeetingConnectionPhase.idle) {
                  return const SizedBox.shrink();
                }
                final showBanner =
                    s.phase == MeetingConnectionPhase.reconnecting ||
                    s.networkHint.toLowerCase().contains('poor');
                if (!showBanner && s.phase == MeetingConnectionPhase.connected) {
                  return const SizedBox.shrink();
                }
                return Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(8),
                  color: s.phase == MeetingConnectionPhase.reconnecting ? Colors.orange.shade100 : Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.phase == MeetingConnectionPhase.reconnecting) const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        if (s.phase == MeetingConnectionPhase.reconnecting) const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${s.networkHint} · reconnects: ${s.reconnectAttempts}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 48, right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'diag',
                    onPressed: () => _openDiagnostics(context),
                    child: const Icon(Icons.analytics_outlined),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'log',
                    onPressed: () => _openLog(context),
                    child: const Icon(Icons.receipt_long),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openDiagnostics(BuildContext context) {
    final s = context.read<SessionPhaseCubit>().state;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Meeting diagnostics'),
        content: SingleChildScrollView(
          child: Text(
            'Phase: ${s.phase.name}\n'
            'Network hint: ${s.networkHint}\n'
            'Reconnect attempts: ${s.reconnectAttempts}\n'
            '${s.lastError.isNotEmpty ? 'Last error: ${s.lastError}\n' : ''}',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openLog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.45,
        minChildSize: 0.25,
        maxChildSize: 0.92,
        builder: (_, scroll) => BlocBuilder<ChimeEventLogCubit, List<ChimeLogEntry>>(
          builder: (context, entries) {
            if (entries.isEmpty) {
              return const Center(child: Text('No events yet'));
            }
            return ListView.builder(
              controller: scroll,
              itemCount: entries.length,
              itemBuilder: (_, i) {
                final e = entries[entries.length - 1 - i];
                return ListTile(
                  dense: true,
                  title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text('${e.at.toIso8601String()}\n${e.detail}', style: const TextStyle(fontSize: 11)),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
