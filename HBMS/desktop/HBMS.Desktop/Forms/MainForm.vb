Imports System
Imports System.Data
Imports System.Drawing
Imports System.IO
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class MainForm
        Inherits Form

        Private ReadOnly _userId As Integer
        Private ReadOnly _fullName As String
        Private ReadOnly _role As String
        Private ReadOnly gridBreakdowns As New DataGridView()
        Private ReadOnly gridAssets As New DataGridView()
        Private ReadOnly gridParts As New DataGridView()
        Private ReadOnly gridCosts As New DataGridView()
        Private ReadOnly gridEscalations As New DataGridView()
        Private ReadOnly gridUptime As New DataGridView()
        Private ReadOnly refreshTimer As New Timer() With {.Interval = 60000}
        Private ReadOnly status As New StatusStrip()

        Public Sub New(userId As Integer, fullName As String, role As String)
            _userId = userId
            _fullName = fullName
            _role = role

            Text = "HBMS | Operations Console"
            WindowState = FormWindowState.Maximized
            MinimumSize = New Size(1000, 650)

