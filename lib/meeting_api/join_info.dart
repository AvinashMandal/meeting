import 'dart:convert';

/// Join payload aligned with AWS demo native [join] flat map.
class JoinInfo {
  JoinInfo({required this.meeting, required this.attendee});

  final Meeting meeting;
  final AttendeeInfo attendee;

  factory JoinInfo.fromAssessmentResponse(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final meetingJson = data['meeting'] as Map<String, dynamic>;
    final attendeeJson = data['attendee'] as Map<String, dynamic>;
    return JoinInfo(
      meeting: Meeting.fromAssessment(meetingJson),
      attendee: AttendeeInfo.fromAssessment(attendeeJson),
    );
  }

  Map<String, dynamic> toNativeJoinMap() => {
    'MeetingId': meeting.meetingId,
    'ExternalMeetingId': meeting.externalMeetingId,
    'MediaRegion': meeting.mediaRegion,
    'AudioHostUrl': meeting.mediaPlacement.audioHostUrl,
    'AudioFallbackUrl': meeting.mediaPlacement.audioFallbackUrl,
    'SignalingUrl': meeting.mediaPlacement.signalingUrl,
    'TurnControlUrl': meeting.mediaPlacement.turnControlUrl,
    'ExternalUserId': attendee.externalUserId,
    'AttendeeId': attendee.attendeeId,
    'JoinToken': attendee.joinToken,
  };

  String get meetingIdForSharing => meeting.meetingId;
}

class Meeting {
  Meeting({
    required this.meetingId,
    required this.externalMeetingId,
    required this.mediaRegion,
    required this.mediaPlacement,
  });

  final String meetingId;
  final String externalMeetingId;
  final String mediaRegion;
  final MediaPlacement mediaPlacement;

  factory Meeting.fromAssessment(Map<String, dynamic> json) {
    final placement = json['MediaPlacement'] as Map<String, dynamic>?;
    return Meeting(
      meetingId: json['MeetingId'] as String,
      externalMeetingId: (json['ExternalMeetingId'] as String?) ?? '',
      mediaRegion: json['MediaRegion'] as String,
      mediaPlacement: placement == null
          ? MediaPlacement.empty()
          : MediaPlacement.fromAssessment(placement),
    );
  }
}

class MediaPlacement {
  MediaPlacement({
    required this.audioHostUrl,
    required this.audioFallbackUrl,
    required this.signalingUrl,
    required this.turnControlUrl,
  });

  final String audioHostUrl;
  final String audioFallbackUrl;
  final String signalingUrl;
  final String turnControlUrl;

  factory MediaPlacement.empty() => MediaPlacement(
    audioHostUrl: '',
    audioFallbackUrl: '',
    signalingUrl: '',
    turnControlUrl: '',
  );

  factory MediaPlacement.fromAssessment(Map<String, dynamic> json) {
    return MediaPlacement(
      audioHostUrl: json['AudioHostUrl'] as String? ?? '',
      audioFallbackUrl: json['AudioFallbackUrl'] as String? ?? '',
      signalingUrl: json['SignalingUrl'] as String? ?? '',
      turnControlUrl: json['TurnControlUrl'] as String? ?? '',
    );
  }
}

class AttendeeInfo {
  AttendeeInfo({
    required this.externalUserId,
    required this.attendeeId,
    required this.joinToken,
  });

  final String externalUserId;
  final String attendeeId;
  final String joinToken;

  factory AttendeeInfo.fromAssessment(Map<String, dynamic> json) {
    return AttendeeInfo(
      externalUserId: json['ExternalUserId'] as String,
      attendeeId: json['AttendeeId'] as String,
      joinToken: json['JoinToken'] as String,
    );
  }
}

class MeetingApiException implements Exception {
  MeetingApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'MeetingApiException: $message';
}

String redactedJoinSummary(Map<String, dynamic> flat) {
  final copy = Map<String, dynamic>.from(flat);
  if (copy.containsKey('JoinToken')) {
    copy['JoinToken'] = '<redacted len=${(copy['JoinToken'] as String).length}>';
  }
  return jsonEncode(copy);
}
