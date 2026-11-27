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
            Using derive As New Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256)
                Return String.Format("PBKDF2${0}${1}${2}", iterations, Convert.ToBase64String(salt), Convert.ToBase64String(derive.GetBytes(32)))
            End Using
        End Function
        Public Shared Function Verify(password As String, encoded As String) As Boolean
            Try
                Dim parts = encoded.Split("$"c)
                If parts.Length <> 4 OrElse parts(0) <> "PBKDF2" Then Return False
                Dim iterations = Integer.Parse(parts(1))
                Dim salt = Convert.FromBase64String(parts(2))
                Dim expected = Convert.FromBase64String(parts(3))
                Using derive As New Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256)
                    Dim actual = derive.GetBytes(expected.Length)
                    If actual.Length <> expected.Length Then Return False
                    Dim diff As Integer = 0
                    For i As Integer = 0 To expected.Length - 1
                        diff = diff Or (CInt(actual(i)) Xor CInt(expected(i)))
                    Next
                    Return diff = 0
                End Using
            Catch
                Return False
            End Try
        End Function
    End Class
End Namespace
