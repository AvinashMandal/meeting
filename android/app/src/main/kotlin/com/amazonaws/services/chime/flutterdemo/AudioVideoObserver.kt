/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: MIT-0
 */

package com.amazonaws.services.chime.flutterdemo

import com.amazonaws.services.chime.flutterdemo.MethodCall as MethodCallFlutter
import com.amazonaws.services.chime.sdk.meetings.audiovideo.AudioVideoObserver
import com.amazonaws.services.chime.sdk.meetings.audiovideo.video.RemoteVideoSource
import com.amazonaws.services.chime.sdk.meetings.session.MeetingSessionStatus

class AudioVideoObserver(val methodChannel: MethodChannelCoordinator) : AudioVideoObserver {
    override fun onAudioSessionCancelledReconnect() {
        // no-op
    }

    override fun onAudioSessionDropped() {
        methodChannel.callFlutterMethod(MethodCallFlutter.audioSessionDidDrop, null)
    }

    override fun onAudioSessionStarted(reconnecting: Boolean) {
        methodChannel.callFlutterMethod(
            MethodCallFlutter.audioSessionStarted,
            mapOf("reconnecting" to reconnecting),
        )
    }

    override fun onAudioSessionStartedConnecting(reconnecting: Boolean) {
        methodChannel.callFlutterMethod(
            MethodCallFlutter.audioSessionStartedConnecting,
            mapOf("reconnecting" to reconnecting),
        )
    }

    override fun onAudioSessionStopped(sessionStatus: MeetingSessionStatus) {
        methodChannel.callFlutterMethod(MethodCallFlutter.audioSessionDidStop, null)
    }

    override fun onConnectionBecamePoor() {
        methodChannel.callFlutterMethod(MethodCallFlutter.connectionBecamePoor, null)
    }

    override fun onConnectionRecovered() {
        methodChannel.callFlutterMethod(MethodCallFlutter.connectionRecovered, null)
    }

    override fun onRemoteVideoSourceAvailable(sources: List<RemoteVideoSource>) {
        // no-op
    }

    override fun onRemoteVideoSourceUnavailable(sources: List<RemoteVideoSource>) {
        // no-op
    }

    override fun onVideoSessionStarted(sessionStatus: MeetingSessionStatus) {
        // no-op
    }

    override fun onVideoSessionStartedConnecting() {
        // no-op
    }

    override fun onVideoSessionStopped(sessionStatus: MeetingSessionStatus) {
        // no-op
    }
}
