import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meeting/app/bridge_binding.dart';
import 'package:meeting/app/lobby_page.dart';
import 'package:meeting/bloc/chime_event_log_cubit.dart';
import 'package:meeting/bloc/session_phase_cubit.dart';
import 'package:meeting/meeting_api/meeting_api_client.dart';
import 'package:meeting/method_channel_coordinator.dart';
import 'package:meeting/view_models/join_meeting_view_model.dart';
import 'package:meeting/view_models/meeting_view_model.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MeetingApp());
}

class MeetingApp extends StatelessWidget {
  const MeetingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ChimeEventLogCubit()),
        BlocProvider(create: (_) => SessionPhaseCubit()),
      ],
      child: MultiProvider(
        providers: [
          Provider(create: (_) => MeetingApiClient()),
          ChangeNotifierProvider(create: (_) => MethodChannelCoordinator()),
          ChangeNotifierProvider(
            create: (c) => JoinMeetingViewModel(c.read<MeetingApiClient>()),
          ),
          ChangeNotifierProvider(create: (c) => MeetingViewModel(c)),
        ],
        child: BridgeBinding(
          child: MaterialApp(
            title: 'Meeting',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
              useMaterial3: true,
            ),
            home: const LobbyPage(),
          ),
        ),
      ),
    );
  }
}
