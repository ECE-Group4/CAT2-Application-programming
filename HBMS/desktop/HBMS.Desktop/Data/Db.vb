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
                        Dim name = TryCast(reader.GetValue(0), String)
                        If String.Equals(name, providerName, StringComparison.OrdinalIgnoreCase) Then
                            Return True
                        End If
                    End While
                End Using
            Catch
            End Try
            Return False
        End Function

        Public Shared Function ResolveHbmsRoot() As String
            Dim dir As New DirectoryInfo(AppContext.BaseDirectory)
            While dir IsNot Nothing
                If Directory.Exists(Path.Combine(dir.FullName, "database")) AndAlso Directory.Exists(Path.Combine(dir.FullName, "portal")) Then
                    Return dir.FullName
                End If
                Dim nested = Path.Combine(dir.FullName, "HBMS")
                If Directory.Exists(Path.Combine(nested, "database")) AndAlso Directory.Exists(Path.Combine(nested, "portal")) Then
                    Return nested
                End If
                dir = dir.Parent
            End While
            Return Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", ".."))
        End Function

        Public Shared Sub Initialize(path As String)
            Dim resolved = path
            If String.Equals(IO.Path.GetExtension(resolved), ".accdb", StringComparison.OrdinalIgnoreCase) AndAlso Not IsProviderAvailable("Microsoft.ACE.OLEDB.12.0") Then
                Dim mdbSibling = IO.Path.ChangeExtension(resolved, ".mdb")
                If File.Exists(mdbSibling) AndAlso IsProviderAvailable("Microsoft.Jet.OLEDB.4.0") Then
                    resolved = mdbSibling
                End If
