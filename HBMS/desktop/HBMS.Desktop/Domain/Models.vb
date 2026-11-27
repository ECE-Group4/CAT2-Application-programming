Imports System

Namespace HBMS.Desktop.Domain
    Public Enum Severity
        Low = 1
        Medium = 2
        High = 3
        Critical = 4
    End Enum

    Public Enum BreakdownStatus
        Reported
        Triaged
        Assigned
        Responded
        InProgress
        AwaitingParts
        Repaired
        Verified
        Closed
        Cancelled
    End Enum

    ' User-defined structured record types representing core domain entities in memory
    Public Structure EquipmentRecord
        Public AssetID As Integer
        Public AssetCode As String
        Public EquipmentName As String
        Public EquipmentCategory As String
        Public WardID As Integer
        Public Criticality As String
