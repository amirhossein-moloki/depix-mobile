package ir.depix.leads

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import ir.depix.leads.data.AuthStore

class DepixApp : Application() {
    override fun onCreate() {
        super.onCreate()
        AuthStore.init(this)
        createLeadsNotificationChannel()
    }

    private fun createLeadsNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_LEADS,
                "درخواست‌های مشتریان",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "ناتیفیکیشن فوری سفارش پروژه، مشاوره و پیام تماس جدید"
                enableVibration(true)
            }
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(channel)
        }
    }

    companion object {
        const val CHANNEL_LEADS = "leads"
        const val ACTION_REFRESH_LEADS = "ir.depix.leads.ACTION_REFRESH_LEADS"
    }
}
