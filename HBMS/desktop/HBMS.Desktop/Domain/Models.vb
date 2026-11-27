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
