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
