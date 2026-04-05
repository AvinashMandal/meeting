/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: MIT-0
 */

import 'dart:io' show InternetAddress, SocketException;

import 'package:flutter/material.dart';
import 'package:meeting/chime/join_session_models.dart';
import 'package:meeting/config/app_config.dart';
import 'package:meeting/logger.dart';
import 'package:meeting/meeting_api/join_info.dart';
import 'package:meeting/meeting_api/meeting_api_client.dart';
import 'package:meeting/method_channel_coordinator.dart';
import 'package:meeting/response_enums.dart';
import 'package:meeting/view_models/meeting_view_model.dart';

class JoinMeetingViewModel extends ChangeNotifier {
  JoinMeetingViewModel(this._api);

  final MeetingApiClient _api;

  bool loadingStatus = false;
  bool joinButtonClicked = false;
  bool error = false;
  String? errorMessage;

  String? lastCreatedMeetingId;

  Future<bool> createMeetingAsHost(
    MeetingViewModel meetingProvider,
    MethodChannelCoordinator methodChannelProvider,
  ) =>
      _runJoinFlow(meetingProvider, methodChannelProvider, () => _api.createMeetingAsAgent());

  Future<bool> joinAsClient(
    MeetingViewModel meetingProvider,
    MethodChannelCoordinator methodChannelProvider,
    String meetingId,
  ) {
    final trimmed = meetingId.trim();
    if (trimmed.isEmpty) {
      _createError('Enter the Meeting ID shared by the host.');
      return Future.value(false);
    }
    return _runJoinFlow(
      meetingProvider,
      methodChannelProvider,
      () => _api.createClientAttendee(trimmed),
    );
  }

  Future<bool> rejoinAsAgent(
    MeetingViewModel meetingProvider,
    MethodChannelCoordinator methodChannelProvider,
    String meetingId,
  ) {
    final trimmed = meetingId.trim();
    if (trimmed.isEmpty) {
      _createError('Enter the Meeting ID to rejoin as host/agent.');
      return Future.value(false);
    }
    return _runJoinFlow(
      meetingProvider,
      methodChannelProvider,
      () => _api.createAgentAttendee(trimmed),
    );
  }

  Future<bool> _runJoinFlow(
    MeetingViewModel meetingProvider,
    MethodChannelCoordinator methodChannelProvider,
    Future<JoinInfo> Function() fetchJoin,
  ) async {
    logger.i('Starting Chime join flow…');
    _resetError();

    final audioOk = await _requestAudioPermissions(methodChannelProvider);
    final videoOk = await _requestVideoPermissions(methodChannelProvider);
    if (!_checkPermissions(audioOk, videoOk)) {
      return false;
    }

    if (!await _isConnectedToInternet()) {
      _createError(Response.not_connected_to_internet);
      return false;
    }

    JoinInfo joinInfo;
    try {
      joinInfo = await fetchJoin();
      lastCreatedMeetingId = joinInfo.meetingIdForSharing;
    } on MeetingApiException catch (e) {
      _createError(e.message);
      return false;
    } catch (e) {
      _createError(e.toString());
      return false;
    }

    meetingProvider.intializeMeetingData(_toBundle(joinInfo));

    final jsonArgs = joinInfo.toNativeJoinMap();
    if (AppConfig.isDebugMode) {
      logger.d('Native join args: ${redactedJoinSummary(jsonArgs)}');
    }

    final joinResponse = await methodChannelProvider.callMethod(MethodCallOption.join, jsonArgs);
    if (joinResponse == null) {
      _createError(Response.null_join_response);
      return false;
    }

    if (joinResponse.result) {
      _toggleLoadingStatus(startLoading: false);
      meetingProvider.initializeLocalAttendee();
      await meetingProvider.listAudioDevices();
      await meetingProvider.initialAudioSelection();
      return true;
    }
    _createError(joinResponse.arguments?.toString() ?? 'Join failed');
    return false;
  }

  ChimeMeetingBundle _toBundle(JoinInfo info) {
    return ChimeMeetingBundle(
      ChimeMeeting(
        info.meeting.meetingId,
        info.meeting.externalMeetingId,
        info.meeting.mediaRegion,
        ChimeMediaPlacement(
          info.meeting.mediaPlacement.audioHostUrl,
          info.meeting.mediaPlacement.audioFallbackUrl,
          info.meeting.mediaPlacement.signalingUrl,
          info.meeting.mediaPlacement.turnControlUrl,
        ),
      ),
      ChimeAttendee(
        info.attendee.externalUserId,
        info.attendee.attendeeId,
        info.attendee.joinToken,
      ),
    );
  }

  Future<bool> _requestAudioPermissions(MethodChannelCoordinator methodChannelProvider) async {
    final audioPermission = await methodChannelProvider.callMethod(MethodCallOption.manageAudioPermissions);
    if (audioPermission == null) {
      return false;
    }
    if (audioPermission.result) {
      logger.i(audioPermission.arguments?.toString() ?? '');
    } else {
      logger.e(audioPermission.arguments?.toString() ?? '');
    }
    return audioPermission.result;
  }

  Future<bool> _requestVideoPermissions(MethodChannelCoordinator methodChannelProvider) async {
    final videoPermission = await methodChannelProvider.callMethod(MethodCallOption.manageVideoPermissions);
    if (videoPermission != null) {
      if (videoPermission.result) {
        logger.i(videoPermission.arguments?.toString() ?? '');
      } else {
        logger.e(videoPermission.arguments?.toString() ?? '');
      }
      return videoPermission.result;
    }
    return false;
  }

  bool _checkPermissions(bool audioPermissions, bool videoPermissions) {
    if (!audioPermissions && !videoPermissions) {
      _createError(Response.audio_and_video_permission_denied);
      return false;
    }
    if (!audioPermissions) {
      _createError(Response.audio_not_authorized);
      return false;
    }
    if (!videoPermissions) {
      _createError(Response.video_not_authorized);
      return false;
    }
    return true;
  }

  void _createError(String errorMessage) {
    error = true;
    this.errorMessage = errorMessage;
    logger.e(errorMessage);
    _toggleLoadingStatus(startLoading: false);
    notifyListeners();
  }

  void _resetError() {
    _toggleLoadingStatus(startLoading: true);
    error = false;
    errorMessage = null;
    notifyListeners();
  }

  void _toggleLoadingStatus({required bool startLoading}) {
    loadingStatus = startLoading;
    notifyListeners();
  }

  Future<bool> _isConnectedToInternet() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    }
    return false;
  }
}
