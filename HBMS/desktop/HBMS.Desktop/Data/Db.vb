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
            End If
            ActiveDatabasePath = resolved
            If String.Equals(IO.Path.GetExtension(resolved), ".mdb", StringComparison.OrdinalIgnoreCase) Then
                ConnectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" & resolved & ";Persist Security Info=False;"
            Else
                ConnectionString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & resolved & ";Persist Security Info=False;"
            End If
        End Sub

        Public Shared Function OpenConnection() As OleDbConnection
            Dim c As New OleDbConnection(ConnectionString)
            c.Open()
            Return c
        End Function
        Public Shared Function Query(sql As String, ParamArray parameters As OleDbParameter()) As DataTable
            Using c = OpenConnection(), cmd As New OleDbCommand(sql, c), da As New OleDbDataAdapter(cmd)
                If parameters IsNot Nothing Then cmd.Parameters.AddRange(parameters)
                Dim t As New DataTable()
                da.Fill(t)
                Return t
            End Using
        End Function
        Public Shared Function Execute(sql As String, ParamArray parameters As OleDbParameter()) As Integer
            Using c = OpenConnection(), cmd As New OleDbCommand(sql, c)
                If parameters IsNot Nothing Then cmd.Parameters.AddRange(parameters)
                Return cmd.ExecuteNonQuery()
            End Using
        End Function
        Public Shared Function P(name As String, value As Object, Optional type As OleDbType = OleDbType.VarWChar) As OleDbParameter
            Return New OleDbParameter(name, type) With {.Value = If(value, DBNull.Value)}
        End Function
    End Class
End Namespace
