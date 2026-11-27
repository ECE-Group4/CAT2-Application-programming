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
