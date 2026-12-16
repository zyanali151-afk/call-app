/// Enum representing the lifecycle state of a call.
enum CallState {
  idle,
  ringing,
  connecting,
  active,
  held,
  ended,
  missed,
}

/// Direction of the call.
enum CallDirection {
  incoming,
  outgoing,
}

/// Type of call.
enum CallType {
  voice,
  video,
}

/// Immutable snapshot of a call.
class CallInfo {
  final String id;
  final String handle;
  final String? callerName;
  final String? callerPhotoUrl;
  final CallDirection direction;
  final CallState state;
  final CallType type;
  final int startedAt;
  final int? connectedAt;
  final int? endedAt;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isOnHold;
  final bool isVoicemail;
  final bool isRingtoneSaved;

  const CallInfo({
    required this.id,
    required this.handle,
    this.callerName,
    this.callerPhotoUrl,
    required this.direction,
    required this.state,
    this.type = CallType.voice,
    required this.startedAt,
    this.connectedAt,
    this.endedAt,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isOnHold = false,
    this.isVoicemail = false,
    this.isRingtoneSaved = false,
  });

  CallInfo copyWith({
    String? id,
    String? handle,
    String? callerName,
    String? callerPhotoUrl,
    CallDirection? direction,
    CallState? state,
    CallType? type,
    int? startedAt,
    int? connectedAt,
    int? endedAt,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isOnHold,
    bool? isVoicemail,
    bool? isRingtoneSaved,
  }) {
    return CallInfo(
      id: id ?? this.id,
      handle: handle ?? this.handle,
      callerName: callerName ?? this.callerName,
      callerPhotoUrl: callerPhotoUrl ?? this.callerPhotoUrl,
      direction: direction ?? this.direction,
      state: state ?? this.state,
      type: type ?? this.type,
      startedAt: startedAt ?? this.startedAt,
      connectedAt: connectedAt ?? this.connectedAt,
      endedAt: endedAt ?? this.endedAt,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isOnHold: isOnHold ?? this.isOnHold,
      isVoicemail: isVoicemail ?? this.isVoicemail,
      isRingtoneSaved: isRingtoneSaved ?? this.isRingtoneSaved,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallInfo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          handle == other.handle &&
          state == other.state;

  @override
  int get hashCode => id.hashCode ^ handle.hashCode ^ state.hashCode;

  @override
  String toString() =>
      'CallInfo(id: $id, handle: $handle, state: $state, direction: $direction)';
}
