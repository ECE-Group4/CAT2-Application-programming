Imports System.Drawing
Imports System.Windows.Forms

Namespace HBMS.Desktop.Forms
    Public Class ConfirmDialog
        Inherits Form

        Public Sub New(title As String, message As String)
            Text = title
            StartPosition = FormStartPosition.CenterParent
            FormBorderStyle = FormBorderStyle.FixedDialog
            MinimizeBox = False
            MaximizeBox = False
