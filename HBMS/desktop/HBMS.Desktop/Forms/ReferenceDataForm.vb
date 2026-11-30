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
            page.Controls.Add(New Label() With {.Text = label, .Location = New Point(20, y + 4), .AutoSize = True})
            control.Location = New Point(175, y)
            control.Width = 260
            page.Controls.Add(control)
        End Sub

        Private Function AddGrid(page As TabPage, loader As Func(Of DataTable)) As DataGridView
            Dim grid As New DataGridView() With {
                .Location = New Point(455, 20),
                .Size = New Size(415, 470),
                .Anchor = AnchorStyles.Top Or AnchorStyles.Bottom Or AnchorStyles.Left Or AnchorStyles.Right,
                .ReadOnly = True,
                .AllowUserToAddRows = False,
                .AllowUserToDeleteRows = False,
                .AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                .SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                .BackgroundColor = Color.White,
                .DataSource = loader()
            }
            page.Controls.Add(grid)
            Return grid
        End Function

        Private Function AddSave(page As TabPage, caption As String, action As Action, Optional refresh As Action = Nothing) As Button
            Dim btn As New Button() With {
                .Text = caption,
                .Location = New Point(175, 360),
                .Width = 150,
                .Height = 32
            }
            AddHandler btn.Click,
                Sub()
                    Try
                        action()
                        If refresh IsNot Nothing Then refresh()
                        MessageBox.Show("Record saved.", "HBMS", MessageBoxButtons.OK, MessageBoxIcon.Information)
                    Catch ex As Exception
                        MessageBox.Show(ex.Message, "Unable to save record", MessageBoxButtons.OK, MessageBoxIcon.Warning)
                    End Try
                End Sub
            page.Controls.Add(btn)
            Return btn
        End Function

        Private Function BuildWardTab() As TabPage
            Dim page = NewTab("Wards")
            Dim grid = AddGrid(page, AddressOf HbmsService.GetWards)
            grid.Location = New Point(20, 20)
            grid.Size = New Size(850, 470)
            Return page
        End Function

        Private Function BuildUserTab() As TabPage
            Dim page = NewTab("Staff accounts")
            Dim txtName As New TextBox()
            Dim txtUser As New TextBox()
            Dim txtPassword As New TextBox() With {.UseSystemPasswordChar = True}
            Dim cboRole As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList}
            cboRole.Items.AddRange({"ADMIN", "SUPERVISOR", "ENGINEER", "WARD_REPORTER", "STORE", "EXECUTIVE"})
            cboRole.SelectedIndex = 2

            AddInput(page, "Full name", txtName, 35)
            AddInput(page, "Username", txtUser, 85)
            AddInput(page, "Password (10+ chars)", txtPassword, 135)
            AddInput(page, "Role", cboRole, 185)

            Dim loadUsers = Function() Database.Db.Query("SELECT UserID,FullName,Username,RoleName,IsActive FROM Users ORDER BY UserID")
            Dim grid = AddGrid(page, loadUsers)
            AddSave(
                page,
                "Create account",
                Sub() HbmsService.AddUser(txtName.Text, txtUser.Text, txtPassword.Text, CStr(cboRole.SelectedItem)),
                Sub() grid.DataSource = loadUsers()
            )
            Return page
        End Function

        Private Function BuildVendorTab() As TabPage
            Dim page = NewTab("Vendors")
            Dim txtCode As New TextBox()
            Dim txtName As New TextBox()
            Dim txtContact As New TextBox()
            Dim txtPhone As New TextBox()
            Dim txtEmail As New TextBox()

            AddInput(page, "Vendor code", txtCode, 35)
            AddInput(page, "Vendor name", txtName, 85)
            AddInput(page, "Contact person", txtContact, 135)
            AddInput(page, "Phone", txtPhone, 185)
            AddInput(page, "Email", txtEmail, 235)

            Dim grid = AddGrid(page, AddressOf HbmsService.GetVendors)
            AddSave(
                page,
                "Add vendor",
                Sub() HbmsService.AddVendor(txtCode.Text, txtName.Text, txtContact.Text, txtPhone.Text, txtEmail.Text),
                Sub() grid.DataSource = HbmsService.GetVendors()
            )
            Return page
        End Function

        Private Function BuildAssetTab() As TabPage
            Dim page = NewTab("Equipment assets")
            Dim txtCode As New TextBox()
            Dim txtName As New TextBox()
            Dim cboCategory As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDown}
            Dim cboWard As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList}
            Dim cboCrit As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList}
            Dim cboVendor As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList}

            cboCategory.Items.AddRange({"Ventilator", "Patient Monitor", "Infusion Pump", "X-Ray"})
            cboCategory.SelectedIndex = 0

            cboWard.DataSource = HbmsService.GetWards()
            cboWard.DisplayMember = "WardName"
            cboWard.ValueMember = "WardID"

            cboCrit.Items.AddRange({"CRITICAL_CARE", "HIGH", "STANDARD"})
            cboCrit.SelectedIndex = 0

            Dim vendors = Database.Db.Query("SELECT VendorID,VendorName FROM Vendors WHERE IsActive=True ORDER BY VendorName")
            Dim vendorTable As DataTable = vendors.Copy()
            Dim noneRow = vendorTable.NewRow()
            noneRow("VendorID") = 0
            noneRow("VendorName") = "No assigned vendor"
            vendorTable.Rows.InsertAt(noneRow, 0)

            cboVendor.DataSource = vendorTable
            cboVendor.DisplayMember = "VendorName"
            cboVendor.ValueMember = "VendorID"

            AddInput(page, "Asset code", txtCode, 25)
            AddInput(page, "Equipment name", txtName, 75)
            AddInput(page, "Category", cboCategory, 125)
            AddInput(page, "Ward", cboWard, 175)
            AddInput(page, "Criticality", cboCrit, 225)
            AddInput(page, "Service vendor", cboVendor, 275)

            Dim grid = AddGrid(page, AddressOf HbmsService.GetAssets)
            AddSave(
                page,
                "Register asset",
                Sub()
                    If cboWard.SelectedValue Is Nothing Then Throw New InvalidOperationException("Select a valid ward.")
                    Dim selectedVendor As Object = If(CInt(cboVendor.SelectedValue) = 0, DBNull.Value, CObj(CInt(cboVendor.SelectedValue)))
                    HbmsService.AddAsset(txtCode.Text, txtName.Text, cboCategory.Text, CInt(cboWard.SelectedValue), CStr(cboCrit.SelectedItem), selectedVendor)
                End Sub,
                Sub() grid.DataSource = HbmsService.GetAssets()
            )
            Return page
        End Function

        Private Function BuildPartTab() As TabPage
            Dim page = NewTab("Spare parts")
            Dim txtCode As New TextBox()
            Dim txtName As New TextBox()
            Dim numQty As New NumericUpDown() With {.Maximum = 100000}
            Dim numReorder As New NumericUpDown() With {.Maximum = 100000}
            Dim numCost As New NumericUpDown() With {.Maximum = 100000000, .DecimalPlaces = 2}

            AddInput(page, "Part code", txtCode, 45)
            AddInput(page, "Part name", txtName, 95)
            AddInput(page, "Opening quantity", numQty, 145)
            AddInput(page, "Reorder level", numReorder, 195)
            AddInput(page, "Unit cost (KES)", numCost, 245)

            Dim grid = AddGrid(page, AddressOf HbmsService.GetParts)
            AddSave(
                page,
                "Add spare part",
                Sub() HbmsService.AddPart(txtCode.Text, txtName.Text, CInt(numQty.Value), CInt(numReorder.Value), numCost.Value),
                Sub() grid.DataSource = HbmsService.GetParts()
            )
            Return page
        End Function

        Private Function BuildSlaTab() As TabPage
            Dim page = NewTab("Vendor SLAs")
            Dim cboVendor As New ComboBox() With {.DropDownStyle = ComboBoxStyle.DropDownList}
            Dim txtName As New TextBox() With {.Text = "Standard SLA"}
            Dim numResponse As New NumericUpDown() With {.Maximum = 720, .Minimum = 0.25D, .DecimalPlaces = 2, .Value = 4}
            Dim numResolution As New NumericUpDown() With {.Maximum = 2000, .Minimum = 0.5D, .DecimalPlaces = 2, .Value = 24}

            cboVendor.DataSource = Database.Db.Query("SELECT VendorID,VendorName FROM Vendors WHERE IsActive=True ORDER BY VendorName")
            cboVendor.DisplayMember = "VendorName"
            cboVendor.ValueMember = "VendorID"

            AddInput(page, "Vendor", cboVendor, 45)
            AddInput(page, "SLA name", txtName, 95)
            AddInput(page, "Response hours", numResponse, 145)
            AddInput(page, "Resolution hours", numResolution, 195)

            Dim grid = AddGrid(page, AddressOf HbmsService.GetVendorSlas)
            AddSave(
                page,
                "Add SLA",
                Sub()
                    If cboVendor.SelectedValue Is Nothing Then Throw New InvalidOperationException("Register a vendor before adding an SLA.")
                    HbmsService.AddVendorSla(CInt(cboVendor.SelectedValue), txtName.Text, CDbl(numResponse.Value), CDbl(numResolution.Value))
                End Sub,
                Sub() grid.DataSource = HbmsService.GetVendorSlas()
            )
            Return page
        End Function
    End Class
End Namespace
