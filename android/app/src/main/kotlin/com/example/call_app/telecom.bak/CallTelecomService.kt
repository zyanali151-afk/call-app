package com.example.call_app.telecom

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.telecom.Connection
import android.telecom.ConnectionRequest
import android.telecom.ConnectionService
import android.telecom.DisconnectCause
import android.telecom.PhoneAccount
import android.telecom.PhoneAccountHandle
import android.telecom.TelecomManager
import android.net.Uri
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/** Channel names used to bridge native telecom state to Flutter. */
object TelecomChannels {
    const val METHOD = "call_app.telecom/method"
    const val EVENT  = "call_app.telecom/event"
}

/** Payload keys shared between Kotlin and Dart. */
object TelecomKeys {
    const val CALL_ID    = "callId"
    const val HANDLE     = "handle"
    const val CALLER_NAME= "callerName"
    const val STATE      = "state"
    const val DIRECTION  = "direction"
    const val TIMESTAMP  = "timestamp"
    const val IS_VOICEMAIL = "isVoicemail"
}

class CallTelecomService : ConnectionService() {

    private val TAG = "CallTelecomService"

    // Active in-progress connections keyed by their telecom Connection id.
    private val activeConnections = mutableMapOf<String, CallConnection>()

    // Context for placing outgoing calls via TelecomManager.
    private var serviceContext: Context? = null

    // Bridges exposed to Flutter via MethodChannel / EventChannel.
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private var isRecording = false
    private var recordingSink: EventChannel.EventSink? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    /** Call Flutter with a telecom state event. */
    private fun sendEvent(state: String, callId: String?, handle: String?,
                          callerName: String?, direction: String?, isVoicemail: Boolean = false) {
        val map = mutableMapOf<String, Any?>().apply {
            put(TelecomKeys.STATE, state)
            put(TelecomKeys.CALL_ID, callId)
            put(TelecomKeys.HANDLE, handle)
            put(TelecomKeys.CALLER_NAME, callerName)
            put(TelecomKeys.DIRECTION, direction)
            put(TelecomKeys.TIMESTAMP, System.currentTimeMillis())
            put(TelecomKeys.IS_VOICEMAIL, isVoicemail)
        }
        eventSink?.success(map)
        Log.d(TAG, "Event $state | $handle | $callerName")
    }

    /* ---------- ConnectionService lifecycle ---------- */

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "ConnectionService onCreate")
    }

    override fun onDestroy() {
        activeConnections.values.forEach { it.abort() }
        activeConnections.clear()
        super.onDestroy()
        Log.d(TAG, "ConnectionService onDestroy")
    }

    /** Register the Flutter Method/Event channels. Called from MainActivity after engine start. */
    fun initChannels(binaryMessenger: io.flutter.plugin.common.BinaryMessenger) {
        methodChannel = MethodChannel(binaryMessenger, TelecomChannels.METHOD)
        eventChannel  = EventChannel(binaryMessenger, TelecomChannels.EVENT)

        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                Log.d(TAG, "EventChannel listen")
            }
            override fun onCancel(arguments: Any?) {
                eventSink = null
                Log.d(TAG, "EventChannel cancel")
            }
        })

        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "answer"      -> { val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""; answerCall(id); result.success(null) }
                "decline"     -> { val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""; endCall(id, DisconnectCause.REJECTED); result.success(null) }
                "hangup"      -> { val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""; endCall(id, DisconnectCause.LOCAL); result.success(null) }
                "hold"        -> { val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""; holdCall(id, true); result.success(null) }
                "unhold"      -> { val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""; holdCall(id, false); result.success(null) }
                "mute"        -> { result.success(null) }
                "unmute"      -> { result.success(null) }
                "speakerOn"   -> { result.success(null) }
                "speakerOff"  -> { result.success(null) }
                "startRecording" -> {
                    val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""
                    startCallRecording(id)
                    result.success(null)
                }
                "stopRecording" -> {
                    val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""
                    stopCallRecording(id)
                    result.success(null)
                }
                "isRecording" -> {
                    val id = call.argument<String>(TelecomKeys.CALL_ID) ?: ""
                    result.success(isRecording(id))
                }
                "isDefaultDialer" -> result.success(isDefaultDialer(this@CallTelecomService))
                "requestDefaultDialer" -> {
                    DefaultDialerHelper.requestDefaultDialer(serviceContext ?: this@CallTelecomService) { granted ->
                        result.success(granted)
                    }
                }
                "dial" -> {
                    val number = call.argument<String>("number") ?: ""
                    placeOutgoingCall(number)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /* ---------- Outgoing call creation (native SIM) ---------- */

    override fun onCreateOutgoingConnection(
        phoneAccountHandle: PhoneAccountHandle?,
        connectionRequest: ConnectionRequest
    ): Connection? {
        val id = connectionRequest.connectionId
        val handle = connectionRequest.handle?.schemeSpecificPart ?: "unknown"
        Log.d(TAG, "onCreateOutgoingConnection $id -> $handle")

        val conn = CallConnection(
            context = this,
            id = id,
            handle = handle,
            direction = "outgoing",
            phoneAccountHandle = phoneAccountHandle,
            telecomService = this
        )
        activeConnections[id] = conn
        sendEvent(TelecomKeys.STATE, id, handle, null, "outgoing")
        return conn
    }

    override fun onCreateIncomingConnection(
        phoneAccountHandle: PhoneAccountHandle?,
        connectionRequest: ConnectionRequest
    ): Connection? {
        val id = connectionRequest.connectionId
        val handle = connectionRequest.handle?.schemeSpecificPart ?: "unknown"
        val callerName = connectionRequest.extras?.getString(android.telecom.TelecomManager.EXTRA_INCOMING_CALLER_NAME)
        Log.d(TAG, "onCreateIncomingConnection $id -> $handle ($callerName)")

        val conn = CallConnection(
            context = this,
            id = id,
            handle = handle,
            direction = "incoming",
            callerName = callerName,
            phoneAccountHandle = phoneAccountHandle,
            telecomService = this
        )
        activeConnections[id] = conn
        sendEvent("ringing", id, handle, callerName, "incoming")
        return conn
    }

    override fun onCreateIncomingConnectionFailed(
        phoneAccountHandle: PhoneAccountHandle?,
        connectionRequest: ConnectionRequest
    ) {
        super.onCreateIncomingConnectionFailed(phoneAccountHandle, connectionRequest)
        Log.e(TAG, "onCreateIncomingConnectionFailed")
    }

    override fun onCreateIncompleteConnection(
        phoneAccountHandle: PhoneAccountHandle?,
        connectionRequest: ConnectionRequest
    ): Connection? {
        return null
    }

    override fun onBindIntent(intent: android.content.Intent): android.os.IBinder? {
        return super.onBindIntent(intent)
    }

    override fun onRingingTimeout(connection: Connection) {
        super.onRingingTimeout(connection)
        activeConnections.remove(connection.id)
        sendEvent("missed", connection.id, connection.address?.schemeSpecificPart,
                  connection.callerDisplayName, "incoming")
    }

    /* ---------- Call control actions invoked from Flutter ---------- */

    private fun answerCall(callId: String) {
        activeConnections[callId]?.answer()
    }

    private fun endCall(callId: String, cause: Int) {
        activeConnections[callId]?.destroy(cause)
        activeConnections.remove(callId)
    }

    private fun holdCall(callId: String, hold: Boolean) {
        if (hold) activeConnections[callId]?.hold() else activeConnections[callId]?.unhold()
    }

    /** Publish this app's PhoneAccount to the Telecom manager so it can route calls. */
    fun registerPhoneAccount(context: Context) {
        serviceContext = context
        val tm = context.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
        val accountHandle = PhoneAccountHandle(
            ComponentName(context, CallTelecomService::class.java),
            "call_app_default_account"
        )
        val account = PhoneAccount.builder(accountHandle, "Call App")
            .setCapabilities(PhoneAccount.CAPABILITY_CALL_PROVIDER or PhoneAccount.CAPABILITY_SIM_CALLS)
            .setAddress(null, null)
            .build()
        tm.registerPhoneAccount(account)
        // Enable this app as the default dialer candidate
        tm.clearDefaultDialerPackage()
    }

    fun isDefaultDialer(context: Context): Boolean {
        val tm = context.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
        return tm.defaultDialerPackage == context.packageName
    }

    private fun startCallRecording(callId: String) {
        isRecording = true
        sendEvent("recording_started", callId, null, null, "outgoing")
    }

    private fun stopCallRecording(callId: String) {
        isRecording = false
        sendEvent("recording_stopped", callId, null, null, "outgoing")
    }

    private fun isRecording(callId: String): Boolean = isRecording

    /** Place an outgoing native SIM call via the Telecom framework. */
    private fun placeOutgoingCall(number: String) {
        val tm = serviceContext?.getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            ?: return
        val accountHandle = PhoneAccountHandle(
            ComponentName(serviceContext ?: this@CallTelecomService, CallTelecomService::class.java),
            "call_app_default_account"
        )
        val handle = Uri.fromParts(TelecomManager.SCHEME_TEL, number, null)
        val extras = Bundle().apply {
            putString(TelecomManager.EXTRA_PHONE_NUMBER, number)
            putString(TelecomManager.EXTRA_CALL_SUBJECT, "Call App")
        }
        tm.placeCall(handle, accountHandle, extras)
        Log.d(TAG, "Placed outgoing call to $number")
    }
}

/** Represents a single telecom connection bridging native SIM call state to Flutter. */
class CallConnection private constructor(
    context: android.content.Context,
    id: String,
    handle: String,
    direction: String,
    private val callerName: String?,
    private val phoneAccountHandle: android.telecom.PhoneAccountHandle?,
    private val telecomService: CallTelecomService
) : Connection() {

    init {
        val address = android.net.Uri.fromParts(android.telecom.TelecomManager.SCHEME_TEL, handle, null)
        setAddress(address)
        setDisplayName(callerName)
        setConnectionProperties(Connection.PROPERTY_SELF_MANAGED)
        setConnectionCapabilities(
            Connection.CAPABILITY_SUPPORT_HOLD or
            Connection.CAPABILITY_SUPPORT_MUTE or
            Connection.CAPABILITY_SUPPORT_EMERGENCY_CALLS or
            Connection.CAPABILITY_SIM_CALLS
        )
        setDialingPackage(context.packageName)
        setOwnerPackage(context.packageName)
        phoneAccountHandle?.let { setAccountHandle(it) }
        setState(Connection.STATE_RINGING)
    }

    override fun onAnswer() {
        super.onAnswer()
        setState(Connection.STATE_ACTIVE)
        telecomService.sendEvent("connected", id, handle, callerName, direction)
    }

    override fun onDisconnect() {
        super.onDisconnect()
        setState(Connection.STATE_DISCONNECTED)
        telecomService.sendEvent("ended", id, handle, callerName, direction)
        telecomService.activeConnections.remove(id)
        destroy()
    }

    override fun onAbort() {
        super.onAbort()
        setState(Connection.STATE_ABORTED)
        telecomService.sendEvent("aborted", id, handle, callerName, direction)
        telecomService.activeConnections.remove(id)
        destroy()
    }

    override fun onHold() {
        super.onHold()
        setState(Connection.STATE_HELD)
        telecomService.sendEvent("held", id, handle, callerName, direction)
    }

    override fun onUnhold() {
        super.onUnhold()
        setState(Connection.STATE_ACTIVE)
        telecomService.sendEvent("connected", id, handle, callerName, direction)
    }

    override fun onPostDialWait() {
        super.onPostDialWait()
    }

    override fun onPostDialChar(char: Char) {
        super.onPostDialChar(char)
    }

    override fun onPlayDtmfTone(char: Char) {
        super.onPlayDtmfTone(char)
    }

    override fun onStopDtmfTone() {
        super.onStopDtmfTone()
    }

    override fun onRecordingStateChanged(recordingState: Int) {
        super.onRecordingStateChanged(recordingState)
    }

    override fun onSetRttEnabled(enabled: Boolean) {
        super.onSetRttEnabled(enabled)
    }

    override fun onSetRttCharacterCountLimit(characterCountLimit: Int) {
        super.onSetRttCharacterCountLimit(characterCountLimit)
    }

    override fun onCallAudioStateChanged(callAudioState: android.telecom.CallAudioState) {
        super.onCallAudioStateChanged(callAudioState)
    }

    override fun onConnectionEvent(event: String, extras: android.os.Bundle?) {
        super.onConnectionEvent(event, extras)
    }
}
