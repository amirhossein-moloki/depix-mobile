B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private SvLogin As ScrollView
	Private EdtUsername As EditText
	Private EdtPassword As EditText
	Private BtnLogin As Button
	Private LblError As B4XView
	Private LastW As Int
	Private LastH As Int
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Theme.COLOR_BG_PRIMARY
	B4XPages.SetTitle(Me, "ورود به پنل Depix")
	BuildUI(GetPageWidth, GetPageHeight)
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Width <= 0 Or Height <= 0 Then Return
	If Width = LastW And Height = LastH Then Return
	Dim savedUser As String = ""
	Dim savedPass As String = ""
	Dim savedErr As String = ""
	Dim errVisible As Boolean = False
	If EdtUsername.IsInitialized Then savedUser = EdtUsername.Text
	If EdtPassword.IsInitialized Then savedPass = EdtPassword.Text
	If LblError.IsInitialized Then
		savedErr = LblError.Text
		errVisible = LblError.Visible
	End If
	BuildUI(Width, Height)
	EdtUsername.Text = savedUser
	EdtPassword.Text = savedPass
	LblError.Text = savedErr
	LblError.Visible = errVisible
End Sub

Private Sub B4XPage_Appear
	If EdtPassword.IsInitialized Then EdtPassword.Text = ""
	If LblError.IsInitialized Then LblError.Visible = False
	If BtnLogin.IsInitialized Then SetLoading(False)
End Sub

Private Sub GetPageWidth As Int
	If Root.Width > 0 Then Return Root.Width
	Return 100%x
End Sub

Private Sub GetPageHeight As Int
	If Root.Height > 0 Then Return Root.Height
	Return 100%y
End Sub

Private Sub BuildUI(w As Int, h As Int)
	Root.RemoveAllViews
	LastW = w
	LastH = h

	SvLogin.Initialize(h)
	SvLogin.Color = Theme.COLOR_BG_PRIMARY
	Root.AddView(SvLogin, 0, 0, w, h)

	Dim pad As Int = 24dip
	Dim cardW As Int = Min(420dip, Max(240dip, w - (pad * 2)))
	Dim cardLeft As Int = (w - cardW) / 2
	Dim topY As Int = Max(36dip, Min(80dip, (h - 336dip) / 3))

	Dim pnlCard As B4XView = xui.CreatePanel("")
	SvLogin.Panel.AddView(pnlCard, cardLeft, topY, cardW, 336dip)
	Theme.StyleCard(pnlCard, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim innerW As Int = cardW - 32dip
	Dim y As Int = 24dip

	Dim lblBrand As B4XView = Theme.MakeLabel("DEPIX ADMIN", 13, Theme.COLOR_BRAND_600, True, True)
	pnlCard.AddView(lblBrand, 16dip, y, innerW, 22dip)
	y = y + 26dip

	Dim lblTitle As B4XView = Theme.MakeLabel("ورود به پنل مدیریت", 20, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlCard.AddView(lblTitle, 16dip, y, innerW, 34dip)
	y = y + 48dip

	EdtUsername.Initialize("EdtUsername")
	EdtUsername.Hint = "نام کاربری"
	EdtUsername.SingleLine = True
	Theme.StyleInput(EdtUsername)
	pnlCard.AddView(EdtUsername, 16dip, y, innerW, 48dip)
	y = y + 60dip

	EdtPassword.Initialize("EdtPassword")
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
	Theme.StyleButtonEx(BtnLogin, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD, 14, Theme.COLOR_BRAND_600, 0)
	pnlCard.AddView(BtnLogin, 16dip, y, innerW, 48dip)
	y = y + 48dip

	pnlCard.Height = y + 20dip
	SvLogin.Panel.Width = w
	SvLogin.Panel.Height = Max(h, topY + pnlCard.Height + 36dip)
End Sub

Private Sub EdtPassword_EnterPressed
	BtnLogin_Click
End Sub

Private Sub BtnLogin_Click
	Dim u As String = EdtUsername.Text.Trim
	Dim p As String = EdtPassword.Text
	If u = "" Or p = "" Then
		ShowError("لطفاً نام کاربری و رمز عبور را وارد کنید.")
		Return
	End If

	SetLoading(True)
	Wait For (Starter.GetApi.Login(u, p)) Complete (res As ApiResult)
	If res.Success Then
		Dim fcm As String = AuthStore.GetFcmToken
		If fcm <> "" Then
			Wait For (Starter.GetApi.RegisterFcmToken(fcm)) Complete (fcmRes As ApiResult)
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
