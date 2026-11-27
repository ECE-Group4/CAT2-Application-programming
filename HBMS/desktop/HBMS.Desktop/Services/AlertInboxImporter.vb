Imports System
Imports System.Collections.Generic
Imports System.IO
#If Not NETFRAMEWORK Then
Imports System.Text.Json
#Else
Imports System.Web.Script.Serialization
#End If
Imports HBMS.Desktop.Database

Namespace HBMS.Desktop.Services
    Public NotInheritable Class AlertInboxImporter
        Private Sub New()
        End Sub
        Public Shared Function ImportPending(inboxPath As String, userId As Integer) As Integer
            If Not File.Exists(inboxPath) Then Return 0
            Dim imported = 0
            For Each line In File.ReadLines(inboxPath)
                If String.IsNullOrWhiteSpace(line) Then Continue For
                Dim messageId = ""
                Try
                    Dim assetCode As String = ""
                    Dim severity As String = ""
                    Dim description As String = ""
#If NETFRAMEWORK Then
                    Dim ser As New JavaScriptSerializer()
                    Dim dict = ser.Deserialize(Of Dictionary(Of String, Object))(line)
                    If dict Is Nothing Then Continue For
                    messageId = Convert.ToString(dict("messageId"))
