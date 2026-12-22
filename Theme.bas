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

	' Radius
	Public Const RADIUS_SM As Int = 6dip
	Public Const RADIUS_MD As Int = 12dip
	Public Const RADIUS_CARD As Int = 22dip
	Public Const RADIUS_FULL As Int = 999dip
End Sub

Public Sub StyleCard(pnl As B4XView, bg As Int, borderColor As Int, radiusDip As Int)
	pnl.SetColorAndBorder(bg, 1dip, borderColor, radiusDip)
End Sub

Public Sub StyleButton(btn As Button, bg As Int, textColor As Int, radiusDip As Int)
	Dim xv As B4XView = btn
	xv.SetColorAndBorder(bg, 0, bg, radiusDip)
	xv.TextColor = textColor
	xv.Font = xui.CreateDefaultBoldFont(14)
End Sub

Public Sub StyleInput(edt As EditText)
	Dim xv As B4XView = edt
	xv.SetColorAndBorder(COLOR_BG_SECONDARY, 1dip, COLOR_BORDER_SUBTLE, RADIUS_MD)
	xv.TextColor = COLOR_TEXT_PRIMARY
	edt.HintColor = COLOR_TEXT_MUTED
	edt.Gravity = Bit.Or(Gravity.RIGHT, Gravity.CENTER_VERTICAL)
	edt.Padding = Array As Int(12dip, 8dip, 12dip, 8dip)
End Sub

Public Sub MakeLabel(text As String, size As Float, color As Int, isBold As Boolean, alignRight As Boolean) As B4XView
	Dim lbl As Label
	lbl.Initialize("")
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
