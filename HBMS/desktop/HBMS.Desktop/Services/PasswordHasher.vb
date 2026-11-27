Imports System
Imports System.Security.Cryptography

Namespace HBMS.Desktop.Services
    Public NotInheritable Class PasswordHasher
        Private Sub New()
        End Sub
        Public Shared Function HashPassword(password As String) As String
            Dim salt(15) As Byte
            Using rng = RandomNumberGenerator.Create()
                rng.GetBytes(salt)
            End Using
            Const iterations As Integer = 150000
