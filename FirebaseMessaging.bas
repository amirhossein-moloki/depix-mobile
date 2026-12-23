B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Receiver
Version=12.8
@EndOfDesignText@
Sub Process_Globals
	Private fm As FirebaseMessaging
End Sub

Private Sub Receiver_Receive (FirstTime As Boolean, StartingIntent As Intent)
	Try
		If FirstTime Or fm.IsInitialized = False Then
			fm.Initialize("fm")
		End If
		If StartingIntent.IsInitialized Then
			fm.HandleIntent(StartingIntent)
		End If
	Catch
		Log("FirebaseMessaging Receiver_Receive error: " & LastException.Message)
	End Try
End Sub

Public Sub SubscribeToTopics
	Try
		If fm.IsInitialized = False Then
			fm.Initialize("fm")
		End If
		fm.SubscribeToTopic("general")
		If fm.Token <> "" Then
			AuthStore.SaveFcmToken(fm.Token)
			If AuthStore.IsLoggedIn Then
				Wait For (Starter.GetApi.RegisterFcmToken(fm.Token)) Complete (res As ApiResult)
			End If
		End If
	Catch
		Log("FirebaseMessaging SubscribeToTopics error: " & LastException.Message)
	End Try
End Sub

Sub fm_TokenRefresh (Token As String)
	Try
		AuthStore.SaveFcmToken(Token)
		If AuthStore.IsLoggedIn Then
			Wait For (Starter.GetApi.RegisterFcmToken(Token)) Complete (res As ApiResult)
		End If
	Catch
		Log("FirebaseMessaging TokenRefresh error: " & LastException.Message)
	End Try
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

	If B4XPages.IsInitialized And AuthStore.IsLoggedIn Then
		CallSubDelayed(B4XPages.MainPage, "RefreshFromPush")
	End If
End Sub

Private Sub ShowLeadNotification(title As String, body As String, leadId As String)
	Try
		Dim n As NB6
		' کانال با شناسه دقیق leads و اهمیت HIGH مطابق مستندات بک‌اند
		n.Initialize("leads", "درخواست‌های مشتریان", "HIGH")
		n.Color(Theme.COLOR_BRAND_600)
		n.SetDefaults(True, True, True)
		n.AutoCancel(True)
		n.SmallIcon(CreateNotificationIcon)
		Dim tag As String = ""
		If leadId <> "" Then tag = "lead:" & leadId
		n.Build(title, body, tag, Main).Notify(ComputeNotificationId(leadId))
	Catch
		Log("FirebaseMessaging ShowLeadNotification error: " & LastException.Message)
	End Try
End Sub

Private Sub ComputeNotificationId(leadId As String) As Int
	If leadId = "" Then Return 1
	If IsNumber(leadId) Then
		Dim idNum As Long = leadId
		Return Abs(idNum Mod 10000) + 1
	End If
	Dim h As Int = 0
	For i = 0 To leadId.Length - 1
		h = (h * 31 + Asc(leadId.CharAt(i))) Mod 10000
	Next
	Return Abs(h) + 1
End Sub

Private Sub CreateNotificationIcon As Bitmap
	Dim bmp As Bitmap
	bmp.InitializeMutable(24dip, 24dip)
	Dim cvs As Canvas
	cvs.Initialize2(bmp)
	cvs.DrawCircle(12dip, 12dip, 10dip, Theme.COLOR_TEXT_INVERSE, True, 0)
	Return bmp
End Sub
