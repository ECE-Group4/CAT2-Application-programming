Imports System
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OleDb
Imports System.IO
Imports System.Linq
Imports System.Text
#If NETFRAMEWORK Then
Imports System.Web.Script.Serialization
#End If
Imports HBMS.Desktop.Database
Imports HBMS.Desktop.Domain

Namespace HBMS.Desktop.Services
    Public NotInheritable Class HbmsService
        Private Sub New()
        End Sub
        Public Shared Function Authenticate(username As String, password As String) As DataRow
            Dim t = Db.Query("SELECT TOP 1 UserID,FullName,Username,PasswordHash,RoleName FROM Users WHERE Username=? AND IsActive=True", Db.P("u", username))
            If t.Rows.Count = 0 Then Return Nothing
            Dim r = t.Rows(0)
            If PasswordHasher.Verify(password, CStr(r("PasswordHash"))) Then Return r
            Return Nothing
        End Function

        Private Shared Function ParseSeverity(raw As String) As Severity
            Select Case If(raw, "").Trim().ToUpperInvariant()
                Case "CRITICAL" : Return Severity.Critical
                Case "HIGH" : Return Severity.High
                Case "MEDIUM" : Return Severity.Medium
                Case Else : Return Severity.Low
            End Select
        End Function
