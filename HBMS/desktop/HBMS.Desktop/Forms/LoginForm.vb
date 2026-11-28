Imports System
Imports System.Drawing
Imports System.Windows.Forms
Imports HBMS.Desktop.Services

Namespace HBMS.Desktop.Forms
    Public Class LoginForm
        Inherits Form

        Private ReadOnly txtUser As New TextBox() With {.Text = "admin", .Width = 240}
        Private ReadOnly txtPassword As New TextBox() With {.PasswordChar = "●"c, .Width = 240}

        Public Sub New()
            Text = "HBMS | Sign in"
            StartPosition = FormStartPosition.CenterScreen
