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
