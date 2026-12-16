import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_state.dart';
import '../services/native_call_bridge.dart';

/// Empty placeholder call used when no call is active.
const _emptyCall = CallInfo(
  id: '',
  handle: '',
  direction: CallDirection.outgoing,
  state: CallState.idle,
  startedAt: 0,
);

/// Notifier that owns the current call state and bridges to native telecom.
class CallNotifier extends StateNotifier<CallInfo> {
  CallNotifier() : super(_emptyCall) {
    _listenToNativeEvents();
  }

  final NativeCallBridge _bridge = NativeCallBridge.instance;

  StreamSubscription? _sub;

  void _listenToNativeEvents() {
    _bridge.onCallEvent = _handleNativeEvent;
    _bridge.start();
  }

  void _handleNativeEvent(Map<String, dynamic> event) {
    final stateStr = event['state'] as String?;
    final handle = event['handle'] as String?;
    final callerName = event['callerName'] as String?;
    final directionStr = event['direction'] as String?;
    final callId = event['callId'] as String?;

    if (stateStr == null || handle == null || directionStr == null) return;

    final direction =
        directionStr == 'incoming' ? CallDirection.incoming : CallDirection.outgoing;

    final callState = CallState.values.firstWhere(
      (s) => s.name == stateStr,
      orElse: () => CallState.idle,
    );

    state = state.copyWith(
      id: callId ?? state.id,
      handle: handle,
      callerName: callerName,
      direction: direction,
      state: callState,
      startedAt: event['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Dial an outgoing call via native SIM.
  Future<void> dial(String number) async {
    state = state.copyWith(
      handle: number,
      direction: CallDirection.outgoing,
      state: CallState.connecting,
      startedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _bridge.dial(number);
  }

  /// Answer an incoming call.
  Future<void> answer() async {
    await _bridge.answer(state.id);
    state = state.copyWith(state: CallState.active);
  }

  /// Decline an incoming call.
  Future<void> decline() async {
    await _bridge.decline(state.id);
    state = state.copyWith(state: CallState.ended);
  }

  /// Hang up the current call.
  Future<void> hangup() async {
    await _bridge.hangup(state.id);
    state = state.copyWith(state: CallState.ended);
  }

  /// Toggle mute.
  Future<void> toggleMute() async {
    final next = !state.isMuted;
    if (next) {
      await _bridge.mute(state.id);
    } else {
      await _bridge.unmute(state.id);
    }
    state = state.copyWith(isMuted: next);
  }

  /// Toggle speaker.
  Future<void> toggleSpeaker() async {
    final next = !state.isSpeakerOn;
    if (next) {
      await _bridge.speakerOn(state.id);
    } else {
      await _bridge.speakerOff(state.id);
    }
    state = state.copyWith(isSpeakerOn: next);
  }

  /// Toggle hold.
  Future<void> toggleHold() async {
    final next = !state.isOnHold;
    if (next) {
      await _bridge.hold(state.id);
    } else {
      await _bridge.unhold(state.id);
    }
    state = state.copyWith(isOnHold: next);
  }

  /// Mark call as missed (used by voicemail flow).
  void markMissed() {
    state = state.copyWith(state: CallState.missed);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _bridge.dispose();
    super.dispose();
  }
}

/// Empty placeholder call used when no call is active.
const _emptyCall = CallInfo(
  id: '',
  handle: '',
  direction: CallDirection.outgoing,
  state: CallState.idle,
  startedAt: 0,
);

/// Provider for the call notifier.
final callNotifierProvider = StateNotifierProvider<CallNotifier, CallInfo>((ref) {
  return CallNotifier();
});

/// Provider that exposes whether a call is currently active (not idle/ended).
final activeCallProvider = Provider<CallInfo?>((ref) {
  final call = ref.watch(callNotifierProvider);
  return call.state == CallState.idle || call.state == CallState.ended
      ? null
      : call;
});

/// Provider for the native call bridge (useful for direct channel access).
final nativeCallBridgeProvider = Provider<NativeCallBridge>((ref) {
  return NativeCallBridge.instance;
});
