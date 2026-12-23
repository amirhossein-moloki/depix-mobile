package ir.depix.leads.fcm

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import ir.depix.leads.DepixApp
import ir.depix.leads.data.ApiClient
import ir.depix.leads.data.AuthStore
import ir.depix.leads.data.LeadUiMapper
import ir.depix.leads.ui.MainActivity

class DepixFirebaseMessagingService : FirebaseMessagingService() {

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        AuthStore.init(this)
        AuthStore.saveFcmToken(token)
        if (AuthStore.isLoggedIn()) {
            ApiClient.registerFcmToken(token)
        }
    }

    override fun onMessageReceived(message: RemoteMessage) {
        super.onMessageReceived(message)
        AuthStore.init(this)
        val data = message.data
        val leadId = data["lead_id"]?.toLongOrNull() ?: 0L
        val leadType = data["lead_type"].orEmpty()
        val fullName = data["full_name"] ?: message.notification?.body ?: "مشتری جدید"
        val phone = data["phone"].orEmpty()

        val title = message.notification?.title ?: LeadUiMapper.leadTypeLabel(leadType).ifEmpty { "درخواست جدید" }
        val body = if (phone.isNotEmpty()) "$fullName — $phone" else fullName

        showNotification(title, body, leadId)

        if (AuthStore.isLoggedIn()) {
            sendBroadcast(Intent(DepixApp.ACTION_REFRESH_LEADS).setPackage(packageName))
        }
    }

    private fun showNotification(title: String, body: String, leadId: Long) {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            if (leadId > 0L) putExtra("lead_id", leadId.toString())
        }
        val pi = PendingIntent.getActivity(
            this,
            leadId.toInt(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notif = NotificationCompat.Builder(this, DepixApp.CHANNEL_LEADS)
            .setSmallIcon(android.R.drawable.ic_dialog_email)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(pi)
            .build()

        val nm = getSystemService(NotificationManager::class.java)
        nm.notify((leadId % 10000L).toInt() + 1, notif)
    }
}
