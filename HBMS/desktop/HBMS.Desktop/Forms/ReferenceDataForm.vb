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
