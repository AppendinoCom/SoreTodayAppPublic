package com.techcloud.soretoday

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Bundle
import android.view.View

/**
 * What Health Connect opens to show how the app uses health data
 * (`ACTION_SHOW_PERMISSIONS_RATIONALE`, `VIEW_PERMISSION_USAGE`): the
 * privacy policy in the browser. Offline, or on a phone without a browser,
 * it shows the main points itself, with the link.
 */
class HealthPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null && isOnline() && openPolicy()) {
            finish()
            return
        }
        setContentView(R.layout.health_privacy)
        findViewById<View>(R.id.health_privacy_open).setOnClickListener { openPolicy() }
        findViewById<View>(R.id.health_privacy_close).setOnClickListener { finish() }
    }

    private fun isOnline(): Boolean {
        val connectivity = getSystemService(ConnectivityManager::class.java) ?: return false
        val network = connectivity.getNetworkCapabilities(connectivity.activeNetwork)
        return network?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
    }

    /** Opens the policy at its part on health data; `false` without a browser. */
    private fun openPolicy(): Boolean =
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(getString(R.string.health_privacy_url))))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
}
