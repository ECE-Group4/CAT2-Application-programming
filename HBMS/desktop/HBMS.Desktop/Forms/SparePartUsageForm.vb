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
            ClientSize = New Size(470, 230)

            cboJob.DataSource = HbmsService.GetMaintenanceJobs()
            cboJob.DisplayMember = "JobLabel"
            cboJob.ValueMember = "JobID"

            cboPart.DataSource = HbmsService.GetParts()
            cboPart.DisplayMember = "PartName"
            cboPart.ValueMember = "PartID"

            AddField("Maintenance job", cboJob, 35)
            AddField("Spare part", cboPart, 80)
            AddField("Quantity used", numQty, 125)

            Dim btnSave As New Button() With {
                .Text = "Record usage",
