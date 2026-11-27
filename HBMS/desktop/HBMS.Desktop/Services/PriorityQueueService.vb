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

        Private Shared Function Higher(a As HeapEntry, b As HeapEntry) As Boolean
            If a.Item.Severity <> b.Item.Severity Then Return CInt(a.Item.Severity) > CInt(b.Item.Severity)
            Return a.Sequence < b.Sequence
        End Function

        Public Sub Enqueue(item As BreakdownItem)
            Dim entry As HeapEntry
            entry.Item = item
            entry.Sequence = _sequence
            _sequence += 1
            _heap.Add(entry)
            Dim i = _heap.Count - 1
            While i > 0
                Dim p = (i - 1) \ 2
                If Not Higher(_heap(i), _heap(p)) Then Exit While
                Dim swap = _heap(i) : _heap(i) = _heap(p) : _heap(p) = swap : i = p
