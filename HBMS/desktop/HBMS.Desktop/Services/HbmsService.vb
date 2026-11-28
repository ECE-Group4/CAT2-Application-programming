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
