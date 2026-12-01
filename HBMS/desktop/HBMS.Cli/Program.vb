Imports System
Imports System.Collections.Generic
Imports System.IO
Imports System.Text
#If Not NETFRAMEWORK Then
Imports System.Text.Json
#Else
Imports System.Web.Script.Serialization
#End If
Imports HBMS.Desktop.Domain
Imports HBMS.Desktop.Services

Namespace HBMS.Cli
    Public Module Program
        Public Function Main(args As String()) As Integer
            Console.WriteLine("================================================================================")
            Console.WriteLine("  HBMS CROSS-PLATFORM CLI RUNNER (VB.NET)")
