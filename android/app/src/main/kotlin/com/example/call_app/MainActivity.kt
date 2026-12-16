package com.example.call_app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import com.example.call_app.telecom.CallTelecomService
import com.example.call_app.telecom.TelecomChannels
import com.example.call_app.telecom.DefaultDialerHelper

class MainActivity : FlutterActivity() {

    private lateinit var telecomService: CallTelecomService

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val binaryMessenger: BinaryMessenger = flutterEngine.binaryMessenger

        // Initialize the native telecom layer and bind it to the Flutter binary messenger.
        telecomService = CallTelecomService()
        telecomService.initChannels(binaryMessenger)

        // Expose a one-shot method to ask whether we are the default dialer.
        binaryMessenger.setMessageHandler("${TelecomChannels.METHOD}/role") { _, reply ->
            reply.reply(DefaultDialerHelper.isDefaultDialer(this@MainActivity))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Register our PhoneAccount with the Telecom manager so the OS routes SIM calls here.
        telecomService.registerPhoneAccount(applicationContext)
    }

    /** Ask the system to make this app the default dialer. Call this from Flutter via MethodChannel. */
    fun requestDefaultDialer(callback: (Boolean) -> Unit) {
        DefaultDialerHelper.requestDefaultDialer(this@MainActivity) { granted ->
            callback(granted)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
    }
}
