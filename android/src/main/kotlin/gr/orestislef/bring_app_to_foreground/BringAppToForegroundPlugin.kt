package gr.orestislef.bring_app_to_foreground

import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Brings the host app's own task to the foreground from the background.
 *
 * The plugin is [ActivityAware] because a plugin cannot hard-reference the
 * host app's activity class; it resolves the current [Activity] from the
 * [ActivityPluginBinding] at runtime and relaunches the task with
 * `getLaunchIntentForPackage` + `REORDER_TO_FRONT`.
 */
class BringAppToForegroundPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware {

    private lateinit var channel: MethodChannel
    private var applicationContext: Context? = null
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "bring_app_to_foreground")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "bringToFront" -> {
                val act = activity
                if (act == null) {
                    Log.w(TAG, "bringToFront called with no attached Activity; ignoring.")
                    result.success(false)
                    return
                }
                result.success(bringToFront(act))
            }

            "hasPermission" -> {
                val ctx = activity ?: applicationContext
                if (ctx == null) {
                    Log.w(TAG, "hasPermission called before attach; returning false.")
                    result.success(false)
                } else {
                    result.success(canDrawOverlays(ctx))
                }
            }

            "requestPermission" -> {
                val ctx = activity ?: applicationContext
                if (ctx == null) {
                    Log.w(TAG, "requestPermission called before attach; returning false.")
                    result.success(false)
                    return
                }
                requestOverlayPermission(ctx)
                result.success(canDrawOverlays(ctx))
            }

            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        applicationContext = null
    }

    // --- ActivityAware -----------------------------------------------------

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    // --- Core logic --------------------------------------------------------

    /** Returns `true` if the launch was handed to Android without an error. */
    private fun bringToFront(activity: Activity): Boolean {
        return try {
            // Wake the screen and show over the keyguard so the app surfaces
            // even when the device is locked.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                activity.setShowWhenLocked(true)
                activity.setTurnScreenOn(true)
            } else {
                @Suppress("DEPRECATION")
                activity.window.addFlags(
                    WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
                        WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                        WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
                )
            }

            // Relaunch the app's own task to the front. From the background
            // this is only allowed when the app holds SYSTEM_ALERT_WINDOW. The
            // launch intent is resolved by package name so the plugin never has
            // to know the host app's activity class.
            val launch = activity.packageManager
                .getLaunchIntentForPackage(activity.packageName)
            if (launch != null) {
                launch.addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
                activity.startActivity(launch)
            }

            // Fallback: also reorder the task directly.
            val am = activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            @Suppress("DEPRECATION")
            am.moveTaskToFront(activity.taskId, ActivityManager.MOVE_TASK_WITH_HOME)
            true
        } catch (e: Exception) {
            Log.e(TAG, "bringToFront failed", e)
            false
        }
    }

    private fun canDrawOverlays(context: Context): Boolean =
        Settings.canDrawOverlays(context)

    private fun requestOverlayPermission(context: Context) {
        if (canDrawOverlays(context)) return
        try {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:" + context.packageName),
            )
            // NEW_TASK is required when starting from the application context.
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent) // user flips the switch, then returns
        } catch (e: Exception) {
            Log.e(TAG, "Could not open the overlay permission settings page", e)
        }
    }

    companion object {
        private const val TAG = "BringAppToForeground"
    }
}
