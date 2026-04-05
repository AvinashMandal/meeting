/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: MIT-0
 */

import AmazonChimeSDK
import AmazonChimeSDKMedia
import Foundation

class MyAudioVideoObserver: AudioVideoObserver {

    weak var methodChannel: MethodChannelCoordinator?

    init(withMethodChannel methodChannel: MethodChannelCoordinator) {
        self.methodChannel = methodChannel
    }

    func audioSessionDidStartConnecting(reconnecting: Bool) {
        methodChannel?.callFlutterMethod(method: .audioSessionStartedConnecting, args: ["reconnecting": reconnecting])
    }

    func audioSessionDidStart(reconnecting: Bool) {
        methodChannel?.callFlutterMethod(method: .audioSessionStarted, args: ["reconnecting": reconnecting])
    }

    func audioSessionDidDrop() {
        MeetingSession.shared.meetingSession?.logger.info(msg: "Meeting session dropped")
        methodChannel?.callFlutterMethod(method: .audioSessionDidDrop, args: nil)
        methodChannel?.stopAudioVideoFacadeObservers()
    }

    func audioSessionDidStopWithStatus(sessionStatus: MeetingSessionStatus) {
        methodChannel?.stopAudioVideoFacadeObservers()
        MeetingSession.shared.meetingSession?.logger.info(msg: "Meeting session stopped with status \(sessionStatus.description)")
        methodChannel?.callFlutterMethod(method: .audioSessionDidStop, args: nil)
    }

    func audioSessionDidCancelReconnect() {
        // no-op
    }

    func connectionDidRecover() {
        methodChannel?.callFlutterMethod(method: .connectionRecovered, args: nil)
    }

    func connectionDidBecomePoor() {
        methodChannel?.callFlutterMethod(method: .connectionBecamePoor, args: nil)
    }

    func videoSessionDidStartConnecting() {
        MeetingSession.shared.meetingSession?.logger.info(msg: "VideoSession started connecting...")
    }

    func videoSessionDidStartWithStatus(sessionStatus: MeetingSessionStatus) {
        MeetingSession.shared.meetingSession?.logger.info(msg:
            "VideoSession started with status \(sessionStatus.statusCode.description)")
    }

    func videoSessionDidStopWithStatus(sessionStatus: MeetingSessionStatus) {
        MeetingSession.shared.meetingSession?.logger.info(msg: "VideoSession stopped with status \(sessionStatus.statusCode.description)")
    }

    func remoteVideoSourcesDidBecomeAvailable(sources: [RemoteVideoSource]) {
        for remoteSourceAvailable in sources {
            MeetingSession.shared.meetingSession?.logger.info(msg: "Remote video source became available: \(remoteSourceAvailable.attendeeId)")
        }
    }

    func remoteVideoSourcesDidBecomeUnavailable(sources: [RemoteVideoSource]) {
        for remoteSourcesUnavailable in sources {
            MeetingSession.shared.meetingSession?.logger.info(msg: "Remote video source became unavailable: \(remoteSourcesUnavailable.attendeeId)")
        }
    }

    func cameraSendAvailabilityDidChange(available: Bool) {
        // no-op
    }
}
