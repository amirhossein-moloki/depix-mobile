B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=12.8
@EndOfDesignText@
#Region  Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	Public Api As ApiClient
End Sub

Sub Service_Create
	AuthStore.Init
	Api.Initialize
End Sub

Public Sub GetApi As ApiClient
	If Api.IsInitialized = False Then
		Api.Initialize
	End If
	Return Api
End Sub

Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground
End Sub

Sub Service_TaskRemoved
End Sub

Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Log("Application_Error: " & Error)
	Log(StackTrace)
	Return True
End Sub

Sub Service_Destroy

End Sub
