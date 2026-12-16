import 'dart:async';

import 'package:flutter/services.dart';

/// Channel names — must match the Kotlin side (TelecomChannels).
const _kMethodChannel = 'call_app.telecom/method';
const _kEventChannel = 'call_app.telecom/event';
const _kRoleChannel = 'call_app.telecom/method/role';
const _kRecordingChannel = 'call_app.telecom/recording';

/// Bridges Flutter to the native Android ConnectionService / RoleManager.
class NativeCallBridge {
  NativeCallBridge._internal();
  static final NativeCallBridge instance = NativeCallBridge._internal();

  final MethodChannel _methodChannel = const MethodChannel(_kMethodChannel);
  final EventChannel _eventChannel = EventChannel(_kEventChannel);
  final MethodChannel _roleChannel = MethodChannel(_kRoleChannel);
  final MethodChannel _recordingChannel = MethodChannel(_kRecordingChannel);

  StreamSubscription<Map<dynamic, dynamic>>? _eventSubscription;

  /// Callback invoked when the native telecom layer emits a call state event.
  void Function(Map<String, dynamic>)? onCallEvent;

  /// Callback invoked when the native recording layer emits a recording event.
  void Function(Map<String, dynamic>)? onRecordingEvent;

  /// Start listening for native call events.
  void start() {
    _eventSubscription = _eventChannel
        .receiveBroadcastStream()
        .cast<Map<dynamic, dynamic>>()
        .listen(
          (event) => onCallEvent?.call(event.cast<String, dynamic>()),
          onError: (err) => print('Call event stream error: $err'),
        );
    _recordingChannel.setMethodCallHandler((call) async { await _handleRecordingMethod(call); });
  }

  void _handleRecordingMethod(MethodCall call) {
    switch (call.method) {
      case 'startRecording':
        onRecordingEvent?.call({'status': 'started', 'callId': call.arguments['callId']});
        break;
      case 'stopRecording':
        onRecordingEvent?.call({'status': 'stopped', 'callId': call.arguments['callId']});
        break;
      case 'isRecording':
        final isRecording = call.arguments['isRecording'] ?? false;
        onRecordingEvent?.call({'status': isRecording ? 'recording' : 'not_recording', 'callId': call.arguments['callId']});
        break;
    }
  }

  /// Stop listening.
  void stop() {
    _eventSubscription?.cancel();
    _eventSubscription = null;
  }

  // ── Outgoing call ──
  Future<void> dial(String number) async {
    await _methodChannel.invokeMethod('dial', {'number': number});
  }

  // ── In-call controls ──
  Future<void> answer(String callId) async {
    await _methodChannel.invokeMethod('answer', {'callId': callId});
  }

  Future<void> decline(String callId) async {
    await _methodChannel.invokeMethod('decline', {'callId': callId});
  }

  Future<void> hangup(String callId) async {
    await _methodChannel.invokeMethod('hangup', {'callId': callId});
  }

  Future<void> hold(String callId) async {
    await _methodChannel.invokeMethod('hold', {'callId': callId});
  }

  Future<void> unhold(String callId) async {
    await _methodChannel.invokeMethod('unhold', {'callId': callId});
  }

  Future<void> mute(String callId) async {
    await _methodChannel.invokeMethod('mute', {'callId': callId});
  }

  Future<void> unmute(String callId) async {
    await _methodChannel.invokeMethod('unmute', {'callId': callId});
  }

  Future<void> speakerOn(String callId) async {
    await _methodChannel.invokeMethod('speakerOn', {'callId': callId});
  }

  Future<void> speakerOff(String callId) async {
    await _methodChannel.invokeMethod('speakerOff', {'callId': callId});
  }

  // ── Default dialer role ──
  Future<bool> isDefaultDialer() async {
    final result = await _roleChannel.invokeMethod<bool>('isDefaultDialer');
    return result ?? false;
  }

  /// Request the user to set this app as the default dialer.
  /// Returns true if the app is now the default dialer.
  Future<bool> requestDefaultDialer() async {
    final result = await _methodChannel.invokeMethod<bool>('requestDefaultDialer');
    return result ?? false;
  }

  /// Start recording the current call.
  Future<void> startRecording(String callId) async {
    await _recordingChannel.invokeMethod('startRecording', {'callId': callId});
  }

  /// Stop recording the current call.
  Future<void> stopRecording(String callId) async {
    await _recordingChannel.invokeMethod('stopRecording', {'callId': callId});
  }

  /// Check if a call is currently being recorded.
  Future<bool> isRecording(String callId) async {
    final result = await _recordingChannel.invokeMethod<bool>('isRecording', {'callId': callId});
    return result ?? false;
  }

  void dispose() {
    stop();
  }
}
