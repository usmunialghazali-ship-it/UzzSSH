package com.uzzssh.app

import android.content.Intent
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "uzzssh/vpn"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "prepare" -> {
                    val intent = VpnService.prepare(this)
                    if (intent != null) startActivityForResult(intent, 100)
                    result.success(intent == null)
                }
                "start" -> {
                    val i = Intent(this, MyVpnService::class.java)
                    startService(i)
                    result.success(true)
                }
                "stop" -> {
                    val i = Intent(this, MyVpnService::class.java)
                    i.action = "STOP"
                    startService(i)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
