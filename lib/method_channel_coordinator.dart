/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: MIT-0
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meeting/config/app_config.dart';
import 'package:meeting/attendee.dart';
import 'package:meeting/interfaces/audio_video_interface.dart';
import 'package:meeting/interfaces/realtime_interface.dart';
import 'package:meeting/interfaces/video_tile_interface.dart';
import 'package:meeting/logger.dart';
import 'package:meeting/response_enums.dart';
import 'package:meeting/video_tile.dart';
import 'package:meeting/view_models/meeting_view_model.dart';

typedef ChimeBridgeListener = void Function(String name, Object? payload);

class MethodChannelCoordinator extends ChangeNotifier {
  MethodChannelCoordinator();

  final MethodChannel methodChannel = const MethodChannel('com.amazonaws.services.chime.flutterDemo.methodChannel');

  RealtimeInterface? realtimeObserver;
  VideoTileInterface? videoTileObserver;
  AudioVideoInterface? audioVideoObserver;

  ChimeBridgeListener? _bridgeListener;

  void attachBridgeListener(ChimeBridgeListener? listener) {
    _bridgeListener = listener;
  }

  void initializeMethodCallHandler() {
    methodChannel.setMethodCallHandler(methodCallHandler);
    logger.i('Flutter Method Call Handler initialized.');
  }

  void initializeRealtimeObserver(RealtimeInterface realtimeInterface) {
    realtimeObserver = realtimeInterface;
  }

  void initializeAudioVideoObserver(AudioVideoInterface audioVideoInterface) {
    audioVideoObserver = audioVideoInterface;
  }

  void initializeVideoTileObserver(VideoTileInterface videoTileInterface) {
    videoTileObserver = videoTileInterface;
  }

  void initializeObservers(MeetingViewModel meetingProvider) {
    initializeRealtimeObserver(meetingProvider);
    initializeAudioVideoObserver(meetingProvider);
    initializeVideoTileObserver(meetingProvider);
    logger.d('Observers initialized');
  }

  Future<MethodChannelResponse?> callMethod(String methodName, [dynamic args]) async {
    if (AppConfig.isDebugMode) {
      logger.d('Calling $methodName through method channel');
    }
    try {
      final dynamic response = await methodChannel.invokeMethod(methodName, args);
      return MethodChannelResponse.fromJson(response);
    } catch (e) {
      logger.e(e.toString());
      return MethodChannelResponse(false, null);
    }
  }

  Future<void> methodCallHandler(MethodCall call) async {
    try {
      _bridgeListener?.call(call.method, call.arguments);
    } catch (e, st) {
      logger.e('Bridge listener error', error: e, stackTrace: st);
    }

    if (AppConfig.isDebugMode) {
      logger.d('Native → Flutter: ${call.method} args=${call.arguments}');
    }

    try {
      await _dispatchMethodCall(call);
    } catch (e, st) {
      logger.e('Observer dispatch error for ${call.method}', error: e, stackTrace: st);
    }
  }

  Future<void> _dispatchMethodCall(MethodCall call) async {
    switch (call.method) {
      case MethodCallOption.join:
        final Attendee attendee = Attendee.fromJson(call.arguments);
        realtimeObserver?.attendeeDidJoin(attendee);
        break;
      case MethodCallOption.leave:
        final Attendee attendee = Attendee.fromJson(call.arguments);
        realtimeObserver?.attendeeDidLeave(attendee, didDrop: false);
        break;
      case MethodCallOption.drop:
        final Attendee attendee = Attendee.fromJson(call.arguments);
        realtimeObserver?.attendeeDidLeave(attendee, didDrop: true);
        break;
      case MethodCallOption.mute:
        final Attendee attendee = Attendee.fromJson(call.arguments);
        realtimeObserver?.attendeeDidMute(attendee);
        break;
      case MethodCallOption.unmute:
        final Attendee attendee = Attendee.fromJson(call.arguments);
        realtimeObserver?.attendeeDidUnmute(attendee);
        break;
      case MethodCallOption.videoTileAdd:
        final Map<dynamic, dynamic> args = call.arguments as Map<dynamic, dynamic>;
        final String attendeeId = args['attendeeId'] as String;
        final VideoTile videoTile = VideoTile.fromJson(call.arguments);
        videoTileObserver?.videoTileDidAdd(attendeeId, videoTile);
        break;
      case MethodCallOption.videoTileRemove:
        final Map<dynamic, dynamic> args = call.arguments as Map<dynamic, dynamic>;
        final String attendeeId = args['attendeeId'] as String;
        final VideoTile videoTile = VideoTile.fromJson(call.arguments);
        videoTileObserver?.videoTileDidRemove(attendeeId, videoTile);
        break;
      case MethodCallOption.audioSessionDidStop:
        audioVideoObserver?.audioSessionDidStop();
        break;
      default:
        break;
    }
  }
}

class MethodChannelResponse {
  MethodChannelResponse(this.result, this.arguments);

  bool result;
  dynamic arguments;

  factory MethodChannelResponse.fromJson(dynamic json) {
    return MethodChannelResponse(json['result'] as bool, json['arguments']);
  }
}
