B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
' توکن‌های سیستم طراحی استخراج‌شده از docs/DESIGN_SYSTEM.md
Sub Process_Globals
	Public xui As XUI

	' Surfaces & Background
	Public Const COLOR_BG_PRIMARY As Int = 0xFFFFFFFF
	Public Const COLOR_BG_SECONDARY As Int = 0xFFF8F8FA
	Public Const COLOR_BG_TERTIARY As Int = 0xFFF1F1F4
	Public Const COLOR_SURFACE_INVERSE As Int = 0xFF000000

	' Text
	Public Const COLOR_TEXT_PRIMARY As Int = 0xFF000000
	Public Const COLOR_TEXT_SECONDARY As Int = 0xFF52525B
	Public Const COLOR_TEXT_MUTED As Int = 0xFF8E8E93
	Public Const COLOR_TEXT_INVERSE As Int = 0xFFFFFFFF

	' Brand (#991325)
	Public Const COLOR_BRAND_50 As Int = 0xFFFDF2F4
	Public Const COLOR_BRAND_100 As Int = 0xFFFCE6E9
	Public Const COLOR_BRAND_600 As Int = 0xFF991325
	Public Const COLOR_BRAND_700 As Int = 0xFF7A0F1E

	' Borders
	Public Const COLOR_BORDER_SUBTLE As Int = 0xFFE4E4E7
	Public Const COLOR_BORDER_STRONG As Int = 0xFF000000

	' Semantic Status
	Public Const COLOR_SUCCESS As Int = 0xFF15803D
	Public Const COLOR_SUCCESS_BG As Int = 0xFFF0FDF4
	Public Const COLOR_WARNING As Int = 0xFFB45309
	Public Const COLOR_WARNING_BG As Int = 0xFFFFFBEB
	Public Const COLOR_ERROR As Int = 0xFFB91C1C
	Public Const COLOR_ERROR_BG As Int = 0xFFFEF2F2

	' Radius (unscaled dp values; dip cannot be used in Process_Globals/Const)
	Public Const RADIUS_SM As Int = 6
	Public Const RADIUS_MD As Int = 12
	Public Const RADIUS_CARD As Int = 22
	Public Const RADIUS_FULL As Int = 20
End Sub

Public Sub RadiusDip(dp As Int) As Int
	Return DipToCurrent(dp)
End Sub

Public Sub StyleCard(pnl As B4XView, bg As Int, borderColor As Int, radiusDp As Int)
	pnl.SetColorAndBorder(bg, 1dip, borderColor, DipToCurrent(radiusDp))
End Sub

Public Sub StyleButton(btn As Button, bg As Int, textColor As Int, radiusDp As Int)
	StyleButtonEx(btn, bg, textColor, radiusDp, 14, bg, 0)
End Sub

Public Sub StyleButtonEx(btn As Button, bg As Int, textColor As Int, radiusDp As Int, textSize As Float, borderColor As Int, borderDp As Int)
	Dim xv As B4XView = btn
	xv.SetColorAndBorder(bg, DipToCurrent(borderDp), borderColor, DipToCurrent(radiusDp))
	xv.TextColor = textColor
	xv.Font = xui.CreateDefaultBoldFont(textSize)
	btn.Gravity = Gravity.CENTER
	btn.Padding = Array As Int(10dip, 0, 10dip, 0)
End Sub

Public Sub StyleInput(edt As EditText)
	Dim xv As B4XView = edt
	xv.SetColorAndBorder(COLOR_BG_SECONDARY, 1dip, COLOR_BORDER_SUBTLE, DipToCurrent(RADIUS_MD))
	xv.TextColor = COLOR_TEXT_PRIMARY
	xv.TextSize = 14
	edt.HintColor = COLOR_TEXT_MUTED
	edt.Gravity = Bit.Or(Gravity.RIGHT, Gravity.CENTER_VERTICAL)
	edt.Padding = Array As Int(12dip, 4dip, 12dip, 4dip)
End Sub

Public Sub MakeLabel(text As String, size As Float, color As Int, isBold As Boolean, alignRight As Boolean) As B4XView
	Dim lbl As Label
	lbl.Initialize("")
	lbl.SingleLine = False
	lbl.Padding = Array As Int(0, 0, 0, 0)
	Dim xv As B4XView = lbl
	xv.Text = text
	xv.TextColor = color
	If isBold Then
		xv.Font = xui.CreateDefaultBoldFont(size)
	Else
		xv.Font = xui.CreateDefaultFont(size)
	End If
	If alignRight Then
		lbl.Gravity = Bit.Or(Gravity.RIGHT, Gravity.CENTER_VERTICAL)
	Else
		lbl.Gravity = Gravity.CENTER
	End If
	Return xv
End Sub

Public Sub MakeBadge(text As String, textColor As Int, bgColor As Int) As B4XView
	Dim xv As B4XView = MakeLabel(text, 11, textColor, True, False)
	xv.SetColorAndBorder(bgColor, 0, bgColor, DipToCurrent(RADIUS_FULL))
	Dim l As Label = xv
	l.Padding = Array As Int(8dip, 0, 8dip, 0)
	Return xv
End Sub

Public Sub MeasureTextWidth(text As String, size As Float, isBold As Boolean) As Int
	Dim bmp As Bitmap
	bmp.InitializeMutable(2, 2)
	Dim cvs As Canvas
	cvs.Initialize2(bmp)
	Dim tf As Typeface
	If isBold Then
		tf = Typeface.DEFAULT_BOLD
	Else
		tf = Typeface.DEFAULT
	End If
	Return Ceil(cvs.MeasureStringWidth(text, tf, size))
End Sub
