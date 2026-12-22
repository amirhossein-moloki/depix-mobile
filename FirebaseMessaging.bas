B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=12.8
@EndOfDesignText@
#Region  Service Attributes 
	#StartAtBoot: False
#End Region

Sub Process_Globals
	Private fm As FirebaseMessaging
End Sub

Sub Service_Create
	fm.Initialize("fm")
End Sub

Public Sub SubscribeToTopics
	fm.SubscribeToTopic("general")
	If fm.Token <> "" Then
		AuthStore.SaveFcmToken(fm.Token)
	End If
End Sub

Sub Service_Start (StartingIntent As Intent)
	If StartingIntent.IsInitialized Then fm.HandleIntent(StartingIntent)
	Sleep(0)
	Service.StopAutomaticForeground
End Sub

Sub fm_TokenRefresh (Token As String)
	AuthStore.SaveFcmToken(Token)
	If AuthStore.IsLoggedIn Then
		Wait For (ApiClient.RegisterFcmToken(Token)) Complete (res As ApiResult)
	End If
End Sub

Sub fm_MessageArrived (Message As RemoteMessage)
	Dim data As Map = Message.GetData
	Dim leadId As String = Models.SafeStr(data, "lead_id", "")
	Dim leadType As String = Models.SafeStr(data, "lead_type", "")
	Dim fullName As String = Models.SafeStr(data, "full_name", "مشتری جدید")
	Dim phone As String = Models.SafeStr(data, "phone", "")

	Dim title As String = Models.LeadTypeLabel(leadType)
	If title = "" Then title = "درخواست جدید"
	Dim body As String = fullName
	If phone <> "" Then body = fullName & " — " & phone

	ShowLeadNotification(title, body, leadId)

	If AuthStore.IsLoggedIn Then
		CallSubDelayed(B4XPages.MainPage, "RefreshFromPush")
	End If
End Sub

Private Sub ShowLeadNotification(title As String, body As String, leadId As String)
	Dim n As NB6
	' کانال با شناسه دقیق leads و اهمیت HIGH مطابق مستندات بک‌اند
	n.Initialize("leads", "درخواست‌های مشتریان", "HIGH")
	n.Color(Theme.COLOR_BRAND_600)
	n.SetDefaults(True, True, True)
	n.AutoCancel(True)
	n.SmallIcon(CreateNotificationIcon)
	Dim tag As String = ""
	If leadId <> "" Then tag = "lead:" & leadId
	n.Build(title, body, tag, Main).Notify(Abs(leadId.GetHashCode) Mod 10000 + 1)
End Sub

Private Sub CreateNotificationIcon As Bitmap
	Dim bmp As Bitmap
	bmp.InitializeMutable(24dip, 24dip)
	Dim cvs As Canvas
	cvs.Initialize2(bmp)
	cvs.DrawCircle(12dip, 12dip, 10dip, Theme.COLOR_TEXT_INVERSE, True, 0)
	Return bmp
End Sub

Sub Service_Destroy

End Sub
