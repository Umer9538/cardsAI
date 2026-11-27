package com.carbsai.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/**
 * Opens the privacy policy, for Health Connect's "read the privacy policy"
 * link and for Android 14's permission-usage screen.
 *
 * Both of those are **required** for an app that asks for Health Connect
 * permissions: below Android 14 through
 * `androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE`, and on 14 and later
 * through `ACTION_VIEW_PERMISSION_USAGE` with the `HEALTH_PERMISSIONS`
 * category. Google reviews that link when approving the Health Connect
 * declaration, so it has to land on the policy itself.
 *
 * A separate activity rather than an alias onto `MainActivity`, which is the
 * arrangement the plugin's own example ships: the alias starts the whole
 * Flutter engine on Home and leaves the person to go and find the policy, when
 * what they asked for was the policy. This opens the hosted copy and gets out
 * of the way.
 *
 * The URL is also `LegalOperator.privacyUrl` in
 * `lib/features/settings/presentation/legal_content.dart`, which is the source
 * of truth. `health_platform_test.dart` reads this file as text and fails if
 * the two drift — a dead link here is a rejected health declaration.
 */
class HealthPolicyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val policy = Intent(Intent.ACTION_VIEW, Uri.parse(PRIVACY_URL)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            startActivity(policy)
        } catch (_: ActivityNotFoundException) {
            // No browser at all. Opening the app is a worse answer than the
            // policy and a much better one than a dead tap.
            packageManager.getLaunchIntentForPackage(packageName)?.let(::startActivity)
        }
        finish()
    }

    private companion object {
        const val PRIVACY_URL = "https://carbsai.lumylabs.co/privacy"
    }
}
