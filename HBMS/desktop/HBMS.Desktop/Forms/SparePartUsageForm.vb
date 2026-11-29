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
                .Location = New Point(150, 175),
                .Width = 130
            }
            AddHandler btnSave.Click, AddressOf SaveUsage
            Controls.Add(btnSave)
        End Sub

        Private Sub AddField(label As String, control As Control, y As Integer)
            Controls.Add(New Label() With {.Text = label, .Location = New Point(20, y), .AutoSize = True})
            control.Location = New Point(145, y - 4)
            Controls.Add(control)
        End Sub

        Private Sub SaveUsage(sender As Object, e As EventArgs)
            Try
                If cboJob.SelectedValue Is Nothing Then
                    Throw New InvalidOperationException("Assign an engineer to a breakdown first to create a maintenance job.")
                End If
                If cboPart.SelectedValue Is Nothing Then
                    Throw New InvalidOperationException("Register at least one spare part before recording usage.")
                End If

                HbmsService.AddPartUsage(CInt(cboJob.SelectedValue), CInt(cboPart.SelectedValue), CInt(numQty.Value))
                MessageBox.Show("Part usage recorded and stock updated.", "Saved", MessageBoxButtons.OK, MessageBoxIcon.Information)
                DialogResult = DialogResult.OK
                Close()
            Catch ex As Exception
                MessageBox.Show(ex.Message, "Unable to record usage", MessageBoxButtons.OK, MessageBoxIcon.Warning)
            End Try
        End Sub
    End Class
End Namespace
