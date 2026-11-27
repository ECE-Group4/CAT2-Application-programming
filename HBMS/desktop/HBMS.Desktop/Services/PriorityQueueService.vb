Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports HBMS.Desktop.Domain

Namespace HBMS.Desktop.Services
    ' Binary max-heap: Critical > High > Medium > Low; FIFO for equal priority.
    Public Class PriorityQueueService
        Private Structure HeapEntry
            Public Item As BreakdownItem
            Public Sequence As Long
        End Structure

        Private ReadOnly _heap As New List(Of HeapEntry)()
        Private _sequence As Long

