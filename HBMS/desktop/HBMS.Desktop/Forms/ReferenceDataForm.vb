Imports System
Imports System.Data
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class ReferenceDataForm
        Inherits Form

        Public Sub New()
            Text = "HBMS | Manage reference data"
            StartPosition = FormStartPosition.CenterParent
            ClientSize = New Size(900, 560)
            MinimumSize = New Size(820, 520)

            Dim tabs As New TabControl() With {.Dock = DockStyle.Fill}
            tabs.TabPages.Add(BuildAssetTab())
            tabs.TabPages.Add(BuildWardTab())
            tabs.TabPages.Add(BuildVendorTab())
            tabs.TabPages.Add(BuildSlaTab())
            tabs.TabPages.Add(BuildPartTab())
            tabs.TabPages.Add(BuildUserTab())
            Controls.Add(tabs)
        End Sub

        Private Function NewTab(caption As String) As TabPage
            Return New TabPage(caption)
        End Function

        Private Sub AddInput(page As TabPage, label As String, control As Control, y As Integer)
