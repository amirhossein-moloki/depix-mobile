package ir.depix.leads.ui

import android.content.Intent
import android.os.Bundle
import android.text.InputType
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import ir.depix.leads.data.ApiClient
import ir.depix.leads.data.AuthStore

class LoginActivity : AppCompatActivity() {
    private lateinit var edtUser: EditText
    private lateinit var edtPass: EditText
    private lateinit var btnLogin: Button
    private lateinit var lblError: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.layoutDirection = View.LAYOUT_DIRECTION_RTL

        val root = ScrollView(this).apply { setBackgroundColor(UiHelpers.BG_PRIMARY) }
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val p = UiHelpers.dp(this@LoginActivity, 24)
            setPadding(p, UiHelpers.dp(this@LoginActivity, 64), p, p)
        }
        root.addView(container)

        val card = UiHelpers.makeCard(this, 22).apply {
            val p = UiHelpers.dp(this@LoginActivity, 20)
            setPadding(p, UiHelpers.dp(this@LoginActivity, 24), p, UiHelpers.dp(this@LoginActivity, 24))
        }
        container.addView(card)

        card.addView(UiHelpers.makeLabel(this, "DEPIX ADMIN", 13f, UiHelpers.BRAND_600, bold = true))
        card.addView(UiHelpers.makeLabel(this, "ورود به پنل مدیریت", 20f, UiHelpers.TEXT_PRIMARY, bold = true).apply {
            setPadding(0, UiHelpers.dp(this@LoginActivity, 4), 0, UiHelpers.dp(this@LoginActivity, 20))
        })

        edtUser = UiHelpers.makeInput(this, "نام کاربری").apply { isSingleLine = true }
        card.addView(edtUser, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 48)).apply {
            bottomMargin = UiHelpers.dp(this@LoginActivity, 12)
        })

        edtPass = UiHelpers.makeInput(this, "رمز عبور").apply {
            isSingleLine = true
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
        }
        card.addView(edtPass, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 48)).apply {
            bottomMargin = UiHelpers.dp(this@LoginActivity, 10)
        })

        lblError = UiHelpers.makeLabel(this, "", 12f, UiHelpers.ERROR).apply { visibility = View.GONE }
        card.addView(lblError, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
            bottomMargin = UiHelpers.dp(this@LoginActivity, 16)
        })

        btnLogin = UiHelpers.makeButton(this, "ورود", UiHelpers.BRAND_600, UiHelpers.TEXT_INVERSE, 12)
        btnLogin.setOnClickListener { doLogin() }
        card.addView(btnLogin, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 48)))

        setContentView(root)
    }

    private fun doLogin() {
        val u = edtUser.text.toString().trim()
        val p = edtPass.text.toString()
        if (u.isEmpty() || p.isEmpty()) {
            showError("لطفاً نام کاربری و رمز عبور را وارد کنید.")
            return
        }

        btnLogin.isEnabled = false
        btnLogin.text = "در حال ورود..."
        lblError.visibility = View.GONE

        ApiClient.login(u, p) { res ->
            if (res.success) {
                syncFcmTokenIfAvailable()
                startActivity(Intent(this, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
                })
                finish()
            } else {
                btnLogin.isEnabled = true
                btnLogin.text = "ورود"
                showError(res.errorMessage)
            }
        }
    }

    private fun syncFcmTokenIfAvailable() {
        val cached = AuthStore.getFcmToken()
        if (cached.isNotEmpty()) {
            ApiClient.registerFcmToken(cached)
        }
        try {
            if (FirebaseApp.getApps(this).isNotEmpty()) {
                FirebaseMessaging.getInstance().token.addOnSuccessListener { token ->
                    if (!token.isNullOrBlank()) {
                        AuthStore.saveFcmToken(token)
                        ApiClient.registerFcmToken(token)
                    }
                }
            }
        } catch (_: Exception) { }
    }

    private fun showError(msg: String) {
        lblError.text = msg
        lblError.visibility = View.VISIBLE
    }
}
