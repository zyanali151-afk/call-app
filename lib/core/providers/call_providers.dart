import 'package:call_app/core/providers/call_providers.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_state.dart';
import '../services/native_call_bridge.dart';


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

final callNotifierProvider = StateNotifierProvider<CallNotifier, CallInfo>((ref) {
  return CallNotifier();
});
