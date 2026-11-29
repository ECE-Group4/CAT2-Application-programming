Imports System
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class RepairCostForm
        Inherits Form

        Private ReadOnly _userId As Integer
        Private ReadOnly cboJob As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 280}
        Private ReadOnly cboType As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 200}
        Private ReadOnly txtDescription As New TextBox() With {.Width = 280}
        Private ReadOnly numAmount As New NumericUpDown() With {.DecimalPlaces = 2, .Maximum = 100000000, .Width = 150}

        Public Sub New(userId As Integer)
            _userId = userId
