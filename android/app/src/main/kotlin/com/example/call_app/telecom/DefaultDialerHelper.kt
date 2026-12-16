package com.example.call_app.telecom

import android.app.role.RoleManager
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.telecom.TelecomManager
import android.util.Log

/**
 * Helper to request the [android.app.role.RoleManager#ROLE_DIALER] so this app becomes
 * the default phone/dialer app and can intercept native SIM calls.
 *
 * Flow:
 *   1. Check if already the default dialer.
 *   2. If not, request RoleManager to add the app as a role holder.
 *   3. If the role is not available, fall back to TelecomManager default dialer package.
 *   4. Otherwise launch the system Role settings screen for the user to confirm.
 */
object DefaultDialerHelper {
    private val TAG = "DefaultDialerHelper"

    /** Returns true if this package is currently the default dialer. */
    fun isDefaultDialer(context: Context): Boolean {
        val tm = context.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
        return tm.defaultDialerPackage == context.packageName
    }

    /**
     * Request the dialer role.
     *
     * @param context   Android context.
     * @param onResult  Callback invoked on the main thread with the final result.
     */
    fun requestDefaultDialer(context: Context, onResult: (Boolean) -> Unit) {
        if (isDefaultDialer(context)) {
            Log.d(TAG, "Already default dialer")
            Handler(Looper.getMainLooper()).post { onResult(true) }
            return
        }

        val roleManager = context.getSystemService(Context.ROLE_SERVICE) as RoleManager

        // Check whether this app is a candidate for the dialer role.
        if (!roleManager.isRoleAvailable(RoleManager.ROLE_DIALER)) {
            Log.e(TAG, "ROLE_DIALER not available on this device")
            Handler(Looper.getMainLooper()).post { onResult(false) }
            return
        }

        val requestIntent = roleManager.requestRoleAsUser(
            RoleManager.ROLE_DIALER,
            context.packageName,
            null, // userHandle null => current user
            null  // resultReceiver optional
        )

        if (requestIntent != null) {
            // Launch the system role-granting dialog. The calling Activity must
            // use startActivityForResult (or ActivityResultLauncher) and inspect
            // resultCode == Activity.RESULT_OK.
            Log.d(TAG, "Launching role request intent")
            context.startActivity(requestIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            // We cannot know the outcome here; caller should re-check isDefaultDialer() on return.
            Handler(Looper.getMainLooper()).postDelayed({ onResult(isDefaultDialer(context)) }, 1500)
        } else {
            // Direct grant attempt (pre-Q / privileged). Fall back to telecom manager.
            val tm = context.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
            tm.clearDefaultDialerPackage()
            Handler(Looper.getMainLooper()).postDelayed({ onResult(isDefaultDialer(context)) }, 1000)
        }
    }
}
