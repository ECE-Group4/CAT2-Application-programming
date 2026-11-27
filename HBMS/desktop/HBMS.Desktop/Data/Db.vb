Imports System
Imports System.Data
Imports System.Data.OleDb
Imports System.IO

Namespace HBMS.Desktop.Database
    Public NotInheritable Class Db
        Private Sub New()
        End Sub
        Public Shared Property ConnectionString As String
        Public Shared Property ActiveDatabasePath As String

        Public Shared Function IsProviderAvailable(providerName As String) As Boolean
            Try
                Using reader = OleDbEnumerator.GetRootEnumerator()
                    While reader.Read()
