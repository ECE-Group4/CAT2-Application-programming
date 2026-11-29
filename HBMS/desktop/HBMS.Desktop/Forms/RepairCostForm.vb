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
            Text = "Record repair cost"
            StartPosition = FormStartPosition.CenterParent
            ClientSize = New Size(480, 270)

            cboJob.DataSource = HbmsService.GetMaintenanceJobs()
            cboJob.DisplayMember = "JobLabel"
            cboJob.ValueMember = "JobID"

            cboType.Items.AddRange({"Internal Labor", "Spare Parts", "External Vendor Fee", "Other"})
            cboType.SelectedIndex = 0

            AddField("Maintenance job", cboJob, 30)
            AddField("Cost category", cboType, 75)
            AddField("Description", txtDescription, 120)
            AddField("Amount (KES)", numAmount, 165)

            Dim btnSave As New Button() With {
                .Text = "Save cost",
                .Location = New Point(155, 215),
                .Width = 120
            }
            AddHandler btnSave.Click, AddressOf SaveCost
            Controls.Add(btnSave)
        End Sub

        Private Sub AddField(label As String, control As Control, y As Integer)
            Controls.Add(New Label() With {.Text = label, .Location = New Point(20, y), .AutoSize = True})
            control.Location = New Point(150, y - 4)
            Controls.Add(control)
        End Sub

        Private Sub SaveCost(sender As Object, e As EventArgs)
            Try
                If cboJob.SelectedValue Is Nothing Then
                    Throw New InvalidOperationException("Assign an engineer to a breakdown first to create a maintenance job.")
                End If

                HbmsService.AddRepairCost(
                    CInt(cboJob.SelectedValue),
                    CStr(cboType.SelectedItem),
                    txtDescription.Text.Trim(),
                    numAmount.Value,
                    _userId
                )
                MessageBox.Show("Repair cost saved.", "Saved", MessageBoxButtons.OK, MessageBoxIcon.Information)
                DialogResult = DialogResult.OK
                Close()
            Catch ex As Exception
                MessageBox.Show(ex.Message, "Unable to save cost", MessageBoxButtons.OK, MessageBoxIcon.Warning)
            End Try
        End Sub
    End Class
End Namespace
