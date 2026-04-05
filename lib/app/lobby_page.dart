import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meeting/bloc/chime_event_log_cubit.dart';
import 'package:meeting/bloc/session_phase_cubit.dart';
import 'package:meeting/config/app_config.dart';
import 'package:meeting/method_channel_coordinator.dart';
import 'package:meeting/view_models/join_meeting_view_model.dart';
import 'package:meeting/view_models/meeting_view_model.dart';
import 'package:meeting/views/meeting.dart';

import 'package:meeting/app/meeting_with_overlays.dart';

class LobbyPage extends StatefulWidget {
  const LobbyPage({super.key});

  @override
  State<LobbyPage> createState() => _LobbyPageState();
}

class _LobbyPageState extends State<LobbyPage> {
  final _meetingIdController = TextEditingController();
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _linkSub = AppLinks().uriLinkStream.listen((uri) {
      if (!mounted) {
        return;
      }
      if (uri.scheme == 'chimemeeting' && uri.host == 'join') {
        final id = uri.queryParameters['meetingId'];
        if (id != null && id.isNotEmpty) {
          setState(() => _meetingIdController.text = id);
        }
      }
    });
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    _meetingIdController.dispose();
    super.dispose();
  }

  Future<void> _goToMeetingIfOk(bool ok, JoinMeetingViewModel joinVm) async {
    if (!mounted) {
      return;
    }
    if (!ok) {
      context.read<SessionPhaseCubit>().markFailed(joinVm.errorMessage ?? 'Join failed');
      return;
    }
    context.read<SessionPhaseCubit>().markConnected();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MeetingWithOverlays(child: MeetingView()),
      ),
    );
    if (mounted) {
      context.read<SessionPhaseCubit>().reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final joinVm = context.watch<JoinMeetingViewModel>();
    final meetingVm = context.watch<MeetingViewModel>();
    final channel = context.read<MethodChannelCoordinator>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meeting — Assessment'),
        actions: [
          IconButton(
            tooltip: 'Event log',
            icon: const Icon(Icons.list_alt),
            onPressed: () => _openEventLogSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (!AppConfig.hasApiKey)
            Card(
              color: Colors.orange.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Set API key via:\n'
                  'flutter run --dart-define=ASSESSMENT_API_KEY=your_key\n'
                  '(Never commit real keys.)',
                  style: TextStyle(color: Colors.orange.shade900),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Host (agent)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text('Creates a new Chime meeting and joins as agent. Share the Meeting ID with the guest.'),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: joinVm.loadingStatus || joinVm.joinButtonClicked
                ? null
                : () async {
                    joinVm.joinButtonClicked = true;
                    channel.initializeObservers(meetingVm);
                    channel.initializeMethodCallHandler();
                    context.read<SessionPhaseCubit>().startJoining();
                    final ok = await joinVm.createMeetingAsHost(meetingVm, channel);
                    joinVm.joinButtonClicked = false;
                    await _goToMeetingIfOk(ok, joinVm);
                  },
            icon: const Icon(Icons.video_call),
            label: const Text('Create meeting & join as host'),
          ),
          if (joinVm.lastCreatedMeetingId != null) ...[
            const SizedBox(height: 12),
            SelectableText(
              'Meeting ID:\n${joinVm.lastCreatedMeetingId}',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: joinVm.lastCreatedMeetingId ?? ''));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied Meeting ID')));
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Meeting ID'),
            ),
            Text(
              'Deep link (guest):\nchimemeeting://join?meetingId=${joinVm.lastCreatedMeetingId}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const Divider(height: 40),
          const Text(
            'Guest (client)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _meetingIdController,
            decoration: const InputDecoration(
              labelText: 'Meeting ID (UUID)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: joinVm.loadingStatus || joinVm.joinButtonClicked
                ? null
                : () async {
                    joinVm.joinButtonClicked = true;
                    channel.initializeObservers(meetingVm);
                    channel.initializeMethodCallHandler();
                    context.read<SessionPhaseCubit>().startJoining();
                    final ok = await joinVm.joinAsClient(meetingVm, channel, _meetingIdController.text);
                    joinVm.joinButtonClicked = false;
                    await _goToMeetingIfOk(ok, joinVm);
                  },
            child: const Text('Join as client'),
          ),
          const Divider(height: 40),
          const Text(
            'Host rejoin (agent token)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: joinVm.loadingStatus || joinVm.joinButtonClicked
                ? null
                : () async {
                    joinVm.joinButtonClicked = true;
                    channel.initializeObservers(meetingVm);
                    channel.initializeMethodCallHandler();
                    context.read<SessionPhaseCubit>().startJoining();
                    final ok = await joinVm.rejoinAsAgent(meetingVm, channel, _meetingIdController.text);
                    joinVm.joinButtonClicked = false;
                    await _goToMeetingIfOk(ok, joinVm);
                  },
            child: const Text('Rejoin as host using Meeting ID above'),
          ),
          if (joinVm.loadingStatus) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          if (joinVm.error && joinVm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(joinVm.errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
        ],
      ),
    );
  }

  void _openEventLogSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (_, scroll) => BlocBuilder<ChimeEventLogCubit, List<ChimeLogEntry>>(
          builder: (context, entries) {
            return ListView.builder(
              controller: scroll,
              itemCount: entries.length,
              itemBuilder: (_, i) {
                final e = entries[entries.length - 1 - i];
                return ListTile(
                  dense: true,
                  title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${e.at.toIso8601String()}\n${e.detail}'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
