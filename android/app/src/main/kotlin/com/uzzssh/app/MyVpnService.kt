package com.uzzssh.app

import android.content.Intent
import android.net.VpnService
import android.os.ParcelFileDescriptor
import java.io.FileInputStream
import java.io.FileOutputStream

class MyVpnService : VpnService() {
    private var tun: ParcelFileDescriptor? = null
    private var running = false

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "STOP") { stopVpn(); return START_NOT_STICKY }
        startVpn()
        return START_STICKY
    }

    private fun startVpn() {
        if (running) return
        running = true
        val builder = Builder()
            .setSession("UzzSSH")
            .addAddress("10.8.0.2", 24)
            .addRoute("0.0.0.0", 0)
            .addDnsServer("8.8.8.8")
            .setMtu(1500)
        try { tun = builder.establish() } catch (e: Exception) { running = false; return }
        Thread {
            val inp = FileInputStream(tun?.fileDescriptor)
            val out = FileOutputStream(tun?.fileDescriptor)
            val buf = ByteArray(32767)
            while (running) {
                try {
                    val len = inp.read(buf)
                    if (len > 0) { out.write(buf, 0, len); out.flush() }
                } catch (e: Exception) { break }
            }
        }.start()
    }

    private fun stopVpn() {
        running = false
        try { tun?.close() } catch (e: Exception) {}
        tun = null
        stopSelf()
    }

    override fun onDestroy() { stopVpn(); super.onDestroy() }
}
