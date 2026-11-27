Imports System
Imports System.IO
Imports System.Windows.Forms

Namespace HBMS.Desktop
    Friend Module Program
        <STAThread>
        Public Sub Main()
            Application.EnableVisualStyles()
            Application.SetCompatibleTextRenderingDefault(False)
            Dim dbPath = Environment.GetEnvironmentVariable("HBMS_DB_PATH")
            If String.IsNullOrWhiteSpace(dbPath) Then
                Dim root = Database.Db.ResolveHbmsRoot()
                Dim accdb = Path.Combine(root, "database", "HBMS.accdb")
                Dim mdb = Path.Combine(root, "database", "HBMS.mdb")
                If Database.Db.IsProviderAvailable("Microsoft.ACE.OLEDB.12.0") AndAlso File.Exists(accdb) Then
                    dbPath = accdb
                ElseIf File.Exists(mdb) Then
                    dbPath = mdb
                Else
                    dbPath = accdb
                End If
            End If
            Database.Db.Initialize(dbPath)
            Application.Run(New Forms.LoginForm())
        End Sub
    End Module
End Namespace
