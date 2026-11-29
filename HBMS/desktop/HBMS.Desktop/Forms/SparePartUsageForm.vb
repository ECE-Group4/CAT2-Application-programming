Imports System
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class SparePartUsageForm
        Inherits Form

        Private ReadOnly cboPart As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 280}
        Private ReadOnly cboJob As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList, .Width = 280}
        Private ReadOnly numQty As New NumericUpDown() With {.Minimum = 1, .Maximum = 10000, .Value = 1, .Width = 100}

        Public Sub New()
            Text = "Record spare-part usage"
            StartPosition = FormStartPosition.CenterParent
