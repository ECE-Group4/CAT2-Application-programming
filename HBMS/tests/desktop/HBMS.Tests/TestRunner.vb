Imports System
Imports System.Collections.Generic
Imports HBMS.Desktop.Domain
Imports HBMS.Desktop.Services

Namespace HBMS.Tests
    Public Module TestRunner
        Private _passedTests As Integer = 0
        Private _failedTests As Integer = 0

        Public Function Main(args As String()) As Integer
            Console.WriteLine("================================================================================")
            Console.WriteLine("  HBMS DESKTOP AUTOMATED TEST SUITE (Cross-Platform VB.NET / .NET 8)")
            Console.WriteLine("================================================================================")

            RunTest("PriorityQueue - Strict Max-Heap Ordering (Critical > High > Medium > Low)", AddressOf TestPriorityQueueOrdering)
            RunTest("PriorityQueue - Secondary FIFO Ordering for Identical Severity", AddressOf TestPriorityQueueFIFO)
            RunTest("PriorityQueue - Non-destructive Snapshot Inspection", AddressOf TestPriorityQueueSnapshot)
            RunTest("PriorityQueue - Empty Queue Guard Raises InvalidOperationException", AddressOf TestPriorityQueueEmptyGuard)
            RunTest("PasswordHasher - PBKDF2/SHA-256 Hashing and Positive Verification", AddressOf TestPasswordHasherValid)
            RunTest("PasswordHasher - Constant-time Rejection for Invalid Password", AddressOf TestPasswordHasherInvalid)
            RunTest("BreakdownItem - Overdue SLA Evaluation for Open, Closed, and Cancelled States", AddressOf TestBreakdownOverdueEvaluation)
            RunTest("Domain Records - Structured Value Types Integrity", AddressOf TestDomainRecordStructures)
            RunTest("SLA Rule - Critical Care 4-Hour Response Window Cap", AddressOf TestCriticalCareFourHourRule)
            RunTest("Cost Accounting - Composite Maintenance Job Expenditure Formula", AddressOf TestRepairCostAccountingFormula)

            Console.WriteLine("--------------------------------------------------------------------------------")
            Console.WriteLine(String.Format("Total Tests: {0} | Passed: {1} | Failed: {2}", _passedTests + _failedTests, _passedTests, _failedTests))
            Console.WriteLine("================================================================================")

            Return If(_failedTests = 0, 0, 1)
        End Function

        Private Sub RunTest(name As String, action As Action)
            Try
                action()
                Console.WriteLine("  [PASS] " & name)
                _passedTests += 1
            Catch ex As Exception
                Console.WriteLine("  [FAIL] " & name & " - Reason: " & ex.Message)
                _failedTests += 1
            End Try
        End Sub

        Private Sub Assert(condition As Boolean, message As String)
            If Not condition Then
                Throw New InvalidOperationException("Assertion Failed: " & message)
            End If
        End Sub

        Private Sub TestPriorityQueueOrdering()
