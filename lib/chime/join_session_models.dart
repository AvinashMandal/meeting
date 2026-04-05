/// Minimal meeting payload used by [MeetingViewModel] (ported from AWS demo `JoinInfo`).
class ChimeMeetingBundle {
  ChimeMeetingBundle(this.meeting, this.attendee);

  final ChimeMeeting meeting;
  final ChimeAttendee attendee;
}

class ChimeMeeting {
  ChimeMeeting(this.meetingId, this.externalMeetingId, this.mediaRegion, this.mediaPlacement);

  final String meetingId;
  final String externalMeetingId;
  final String mediaRegion;
  final ChimeMediaPlacement mediaPlacement;
}

class ChimeMediaPlacement {
  ChimeMediaPlacement(this.audioHostUrl, this.audioFallbackUrl, this.signalingUrl, this.turnControllerUrl);

  final String audioHostUrl;
  final String audioFallbackUrl;
  final String signalingUrl;
  final String turnControllerUrl;
}

class ChimeAttendee {
  ChimeAttendee(this.externalUserId, this.attendeeId, this.joinToken);

  final String externalUserId;
  final String attendeeId;
  final String joinToken;
}
