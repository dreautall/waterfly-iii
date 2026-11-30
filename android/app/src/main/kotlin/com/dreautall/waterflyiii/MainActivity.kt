package com.dreautall.waterflyiii

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.FlutterInjector
import io.flutter.view.FlutterCallbackInformation
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterFragmentActivity() {
	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		MethodChannel(
			flutterEngine.dartExecutor.binaryMessenger,
			"waterflyiii/notification_apps"
		).setMethodCallHandler { call, result ->
			if (call.method == "manifestQueryPackages") {
				result.success(
					BuildConfig.NOTIFICATION_QUERY_PACKAGES
						.split(",")
						.filter { it.isNotBlank() }
				)
			} else {
				result.notImplemented()
			}
		}
		MethodChannel(
			flutterEngine.dartExecutor.binaryMessenger,
			"waterflyiii/notification_settings"
		).setMethodCallHandler { call, result ->
			when (call.method) {
				// Preference and engine identifiers mirror the pinned notification_listener_service dependency.
				"registerNotificationProcessor" -> {
					val handle = (call.arguments as? Number)?.toLong()
					if (handle == null || FlutterCallbackInformation.lookupCallbackInformation(handle) == null) {
						result.error("invalid_notification_callback", "The notification callback is unavailable.", null)
					} else {
						Thread {
							try {
								check(getSharedPreferences("NotificationCallback", MODE_PRIVATE)
									.edit().putLong("OnReceiveNotification", handle).commit()) {
									"Notification callback could not be persisted."
								}
								runOnUiThread {
									try {
										val engine = FlutterEngineCache.getInstance().get("flutter_engine_main")
										if (engine != null && !engine.dartExecutor.isExecutingDart) {
											val callback = FlutterCallbackInformation.lookupCallbackInformation(handle)
											checkNotNull(callback) { "The notification callback is unavailable." }
											engine.dartExecutor.executeDartCallback(DartExecutor.DartCallback(
												assets,
												FlutterInjector.instance().flutterLoader().findAppBundlePath(),
												callback
											))
										}
										result.success(null)
									} catch (error: RuntimeException) {
										android.util.Log.e("WaterflyListener", "Could not start notification processor", error)
										result.error("notification_processor_start_failed", error.message, null)
									}
								}
							} catch (error: RuntimeException) {
								android.util.Log.e("WaterflyListener", "Could not persist notification callback", error)
								runOnUiThread {
									result.error("notification_callback_write_failed", error.message, null)
								}
							}
						}.start()
					}
				}
				"notificationProcessorReady" -> {
					val engine = FlutterEngineCache.getInstance().get("flutter_engine_main")
					if (engine == null || !engine.dartExecutor.isExecutingDart) {
						result.success(false)
					} else {
						var completed = false
						val handler = Handler(Looper.getMainLooper())
						val timeout = Runnable {
							if (!completed) {
								completed = true
								result.success(false)
							}
						}
						handler.postDelayed(timeout, 1500)
						MethodChannel(engine.dartExecutor.binaryMessenger, "waterflyiii/notification_processor")
							.invokeMethod("ready", null, object : MethodChannel.Result {
								private fun finish(ready: Boolean) {
									if (!completed) {
										completed = true
										handler.removeCallbacks(timeout)
										result.success(ready)
									}
								}
								override fun success(value: Any?) {
									finish(value == true)
								}
								override fun error(code: String, message: String?, details: Any?) = finish(false)
								override fun notImplemented() {
									finish(false)
								}
							})
					}
				}
				"openNotificationListenerSettings" -> {
					result.success(startSettingsActivity(
						Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
					))
				}
				"supportsRuntimeNotificationPermission" -> {
					result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
				}
				"isRuntimeNotificationPermissionPermanentlyDenied" -> {
					if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
						result.success(false)
					} else {
						result.success(
							checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
								PackageManager.PERMISSION_GRANTED &&
								getPreferences(MODE_PRIVATE).getBoolean(
									"requestedPostNotifications",
									false
								) &&
								!shouldShowRequestPermissionRationale(
									Manifest.permission.POST_NOTIFICATIONS
								)
						)
					}
				}
				"markRuntimeNotificationPermissionRequested" -> {
					getPreferences(MODE_PRIVATE)
						.edit()
						.putBoolean("requestedPostNotifications", true)
						.apply()
					result.success(null)
				}
				"openAppNotificationSettings" -> {
					val notificationSettings = Intent(
						Settings.ACTION_APP_NOTIFICATION_SETTINGS
					).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
					if (startSettingsActivity(notificationSettings)) {
						result.success(true)
					} else {
						result.success(startSettingsActivity(
							Intent(
								Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
								Uri.parse("package:$packageName")
							)
						))
					}
				}
				else -> result.notImplemented()
			}
		}
	}

	private fun startSettingsActivity(intent: Intent): Boolean {
		return try {
			startActivity(intent)
			true
		} catch (_: ActivityNotFoundException) {
			false
		}
	}
}
