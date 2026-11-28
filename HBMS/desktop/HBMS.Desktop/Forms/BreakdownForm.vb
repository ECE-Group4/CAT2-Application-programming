Imports System
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class BreakdownForm
        Inherits Form

        Private ReadOnly _userId As Integer
        Private ReadOnly cboAsset As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 330}
        Private ReadOnly cboSeverity As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 180}
        Private ReadOnly txtDescription As New TextBox() With {.Multiline = True, .Width = 330, .Height = 105, .ScrollBars = ScrollBars.Vertical}

        Public Sub New(userId As Integer)
            _userId = userId
