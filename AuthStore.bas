B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
' ذخیره و بازیابی توکن‌های احراز هویت و FCM
Sub Process_Globals
	Private Const STORE_FILE As String = "auth_store.map"
	Private Store As Map
End Sub

Public Sub Init
	If File.Exists(File.DirInternal, STORE_FILE) Then
		Try
			Store = File.ReadMap(File.DirInternal, STORE_FILE)
		Catch
			Log("AuthStore read error: " & LastException.Message)
			Store.Initialize
		End Try
	Else
		Store.Initialize
	End If
End Sub

Private Sub EnsureInit
	If Store.IsInitialized = False Then Init
End Sub

Private Sub Persist
	EnsureInit
	File.WriteMap(File.DirInternal, STORE_FILE, Store)
End Sub

Public Sub IsLoggedIn As Boolean
	EnsureInit
	Return GetAccessToken <> "" And GetRefreshToken <> ""
End Sub

Public Sub SaveAuthResponse(data As Map)
	EnsureInit
	Store.Put("access_token", Models.SafeStr(data, "access_token", ""))
	Store.Put("refresh_token", Models.SafeStr(data, "refresh_token", ""))
	If data.ContainsKey("user") And data.Get("user") <> Null Then
		Dim u As Map = data.Get("user")
		Store.Put("username", Models.SafeStr(u, "username", ""))
		Store.Put("role", Models.SafeStr(u, "role", ""))
	End If
	Persist
End Sub

Public Sub SaveFcmToken(token As String)
	EnsureInit
	Store.Put("fcm_token", token)
	Persist
End Sub

Public Sub GetAccessToken As String
	EnsureInit
	Return Models.SafeStr(Store, "access_token", "")
End Sub

Public Sub GetRefreshToken As String
	EnsureInit
	Return Models.SafeStr(Store, "refresh_token", "")
End Sub

Public Sub GetFcmToken As String
	EnsureInit
	Return Models.SafeStr(Store, "fcm_token", "")
End Sub

Public Sub GetUsername As String
	EnsureInit
	Return Models.SafeStr(Store, "username", "ادمین")
End Sub

Public Sub ClearSession
	EnsureInit
	Dim fcm As String = GetFcmToken
	Store.Clear
	If fcm <> "" Then Store.Put("fcm_token", fcm)
	Persist
End Sub
