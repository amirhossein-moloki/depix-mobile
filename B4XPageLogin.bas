B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private EdtUsername As EditText
	Private EdtPassword As EditText
	Private BtnLogin As Button
	Private LblError As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Theme.COLOR_BG_PRIMARY
	B4XPages.SetTitle(Me, "ورود به پنل Depix")
	BuildUI
End Sub

Private Sub BuildUI
	Dim w As Int = Root.Width
	Dim pad As Int = 24dip
	Dim cardW As Int = w - (pad * 2)

	Dim pnlCard As B4XView = xui.CreatePanel("")
	Root.AddView(pnlCard, pad, 72dip, cardW, 380dip)
	Theme.StyleCard(pnlCard, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim innerW As Int = cardW - 32dip
	Dim y As Int = 24dip

	Dim lblBrand As B4XView = Theme.MakeLabel("DEPIX ADMIN", 13, Theme.COLOR_BRAND_600, True, True)
	pnlCard.AddView(lblBrand, 16dip, y, innerW, 22dip)
	y = y + 26dip

	Dim lblTitle As B4XView = Theme.MakeLabel("ورود به پنل مدیریت", 20, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlCard.AddView(lblTitle, 16dip, y, innerW, 34dip)
	y = y + 48dip

	EdtUsername.Initialize("")
	EdtUsername.Hint = "نام کاربری"
	EdtUsername.SingleLine = True
	Theme.StyleInput(EdtUsername)
	pnlCard.AddView(EdtUsername, 16dip, y, innerW, 48dip)
	y = y + 60dip

	EdtPassword.Initialize("")
	EdtPassword.Hint = "رمز عبور"
	EdtPassword.PasswordMode = True
	EdtPassword.SingleLine = True
	Theme.StyleInput(EdtPassword)
	pnlCard.AddView(EdtPassword, 16dip, y, innerW, 48dip)
	y = y + 58dip

	LblError = Theme.MakeLabel("", 12, Theme.COLOR_ERROR, False, True)
	LblError.Visible = False
	pnlCard.AddView(LblError, 16dip, y, innerW, 36dip)
	y = y + 44dip

	BtnLogin.Initialize("BtnLogin")
	BtnLogin.Text = "ورود"
	Theme.StyleButton(BtnLogin, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD)
	pnlCard.AddView(BtnLogin, 16dip, y, innerW, 48dip)
End Sub

Private Sub BtnLogin_Click
	Dim u As String = EdtUsername.Text.Trim
	Dim p As String = EdtPassword.Text
	If u = "" Or p = "" Then
		ShowError("لطفاً نام کاربری و رمز عبور را وارد کنید.")
		Return
	End If

	SetLoading(True)
	Wait For (ApiClient.Login(u, p)) Complete (res As ApiResult)
	If res.Success Then
		Dim fcm As String = AuthStore.GetFcmToken
		If fcm <> "" Then
			Wait For (ApiClient.RegisterFcmToken(fcm)) Complete (fcmRes As ApiResult)
		End If
		SetLoading(False)
		B4XPages.ShowPageAndRemovePreviousPages("MainPage")
		B4XPages.MainPage.LoadInitialData
	Else
		SetLoading(False)
		ShowError(res.ErrorMessage)
	End If
End Sub

Private Sub SetLoading(loading As Boolean)
	BtnLogin.Enabled = Not(loading)
	If loading Then
		BtnLogin.Text = "در حال ورود..."
		LblError.Visible = False
	Else
		BtnLogin.Text = "ورود"
	End If
End Sub

Private Sub ShowError(msg As String)
	LblError.Text = msg
	LblError.Visible = True
End Sub
