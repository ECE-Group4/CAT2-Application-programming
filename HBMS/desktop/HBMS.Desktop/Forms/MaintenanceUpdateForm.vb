Imports System
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class MaintenanceUpdateForm
        Inherits Form

        Private ReadOnly _breakdownId As Integer
        Private ReadOnly _userId As Integer
        Private ReadOnly cboStatus As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 210}
        Private ReadOnly txtNotes As New TextBox() With {.Multiline = True, .Width = 320, .Height = 100, .ScrollBars = ScrollBars.Vertical}

