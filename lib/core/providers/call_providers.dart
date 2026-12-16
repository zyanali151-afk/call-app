import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_state.dart';
import '../services/native_call_bridge.dart';

/// Empty placeholder call used when no call is active.
const _emptyCall = CallInfo(
  id: '',
  handle: '',
  direction: CallDirection.incoming,
  state: CallState.idle,
  startedAt: 0,
);

/// State notifier that subscribes to the native bridge and drives UI state.
class CallNotifier extends StateNotifier<CallInfo> {
  CallNotifier() : super(_emptyCall) {
    _bridge = NativeCallBridge.instance;
    _bridge.onCallEvent = _onBridgeEvent;
    _bridge.start();
  }

  late final NativeCallBridge _bridge;

  void _onBridgeEvent(Map<String, dynamic> event) {
    final stateStr = (event['state'] as String?) ?? '';
    final parsedState = _parseState(stateStr);
    final directionStr = (event['direction'] as String?) ?? 'incoming';

    final incoming = CallInfo(
      id: (event['callId'] as String?) ?? state.id,
      handle: (event['handle'] as String?) ?? state.handle,
      callerName: event['callerName'] as String?,
      direction: directionStr == 'outgoing'
          ? CallDirection.outgoing
          : CallDirection.incoming,
      state: parsedState,
      startedAt: state.startedAt == 0
          ? DateTime.now().millisecondsSinceEpoch
          : state.startedAt,
      isMuted: state.isMuted,
      isSpeakerOn: state.isSpeakerOn,
      isOnHold: parsedState == CallState.held,
      isVoicemail: (event['isVoicemail'] as bool?) ?? false,
    );
    state = incoming;
  }

  CallState _parseState(String s) {
    switch (s) {
      case 'ringing':
      case 'incoming':
        return CallState.ringing;
      case 'dialing':
      case 'outgoing':
      case 'connecting':
        return CallState.connecting;
      case 'connected':
      case 'active':
        return CallState.active;
      case 'held':
        return CallState.held;
      case 'ended':
      case 'aborted':
      case 'disconnected':
        return CallState.ended;
      case 'missed':
        return CallState.missed;
      default:
        return CallState.idle;
    }
  }

  // ── Actions invoked from UI ──
  Future<void> answer() => _bridge.answer(state.id);

  Future<void> decline() => _bridge.decline(state.id);

  Future<void> hangup() => _bridge.hangup(state.id);

  Future<void> toggleMute() async {
    if (state.isMuted) {
      await _bridge.unmute(state.id);
    } else {
      await _bridge.mute(state.id);
    }
    state = state.copyWith(isMuted: !state.isMuted);
  }

  Future<void> toggleSpeaker() async {
    if (state.isSpeakerOn) {
      await _bridge.speakerOff(state.id);
    } else {
      await _bridge.speakerOn(state.id);
    }
    state = state.copyWith(isSpeakerOn: !state.isSpeakerOn);
  }

  Future<void> toggleHold() async {
    if (state.isOnHold) {
      await _bridge.unhold(state.id);
    } else {
      await _bridge.hold(state.id);
    }
    state = state.copyWith(isOnHold: !state.isOnHold);
  }

  Future<void> dial(String number) async {
    await _bridge.dial(number);
  }

  @override
  void dispose() {
    _bridge.stop();
    _bridge.onCallEvent = null;
    super.dispose();
  }
}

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

/// Main call state provider.
final callNotifierProvider =
    StateNotifierProvider<CallNotifier, CallInfo>((ref) {
  return CallNotifier();
});
