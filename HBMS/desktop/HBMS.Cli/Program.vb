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
            Console.WriteLine("  County Referral Hospital Biomedical Equipment Maintenance & SLA System")
            Console.WriteLine("================================================================================")

            Try
                ' 1. Staff Authentication Simulation
                Console.WriteLine(vbCrLf & "[Step 1] Biomedical Engineer Authentication:")
                Dim engineerUser As String = "dkiprono"
                Dim engineerPassword As String = "Biomed@2026!"
                Dim storedHash = PasswordHasher.HashPassword(engineerPassword)
                Dim authSuccess = PasswordHasher.Verify(engineerPassword, storedHash)
                Console.WriteLine(String.Format("  User: {0} (Lead Biomedical Engineer)", engineerUser))
                Console.WriteLine(String.Format("  PBKDF2 Password Verification: {0}", If(authSuccess, "AUTHENTICATED (Success)", "FAILED")))
                If Not authSuccess Then Return 1

                ' 2. Biomedical Asset Inventory Ingestion
                Console.WriteLine(vbCrLf & "[Step 2] Biomedical Equipment Asset Inventory:")
                Dim assets As New List(Of EquipmentRecord) From {
