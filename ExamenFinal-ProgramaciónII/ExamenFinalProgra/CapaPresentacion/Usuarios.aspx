<%@ Page Title="Usuarios" Language="C#" AutoEventWireup="true" CodeBehind="Usuarios.aspx.cs" Inherits="ExamenFinalProgra.CapaPresentacion.Usuarios" MasterPageFile="~/CapaPresentacion/MasterPage.master" %>

<asp:Content ID="Contenido" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h1>Usuarios</h1>

    <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje" Visible="false" />
    <asp:Label ID="lblSeleccion" runat="server" CssClass="estado-registro" Text="Nuevo registro" />

    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="txtCorreo" Text="Correo:" />
        <asp:TextBox ID="txtCorreo" runat="server" ValidateRequestMode="Disabled" MaxLength="100" placeholder="ejemplo@correo.com" />
    </div>

    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="txtClave" Text="Contraseña:" />
        <asp:TextBox ID="txtClave" runat="server" ValidateRequestMode="Disabled" TextMode="Password" MaxLength="100" placeholder="Entre 6 y 100 caracteres" />
    </div>

    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="ddlPersona" Text="Persona:" />
        <asp:DropDownList ID="ddlPersona" runat="server" />
    </div>

    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="ddlRol" Text="Rol:" />
        <asp:DropDownList ID="ddlRol" runat="server" />
    </div>

    <div class="acciones">
        <asp:Button ID="btnAgregar" runat="server" Text="Agregar" OnClick="btnAgregar_Click" />
        <asp:Button ID="btnModificar" runat="server" Text="Guardar cambios" OnClick="btnModificar_Click" Enabled="false" />
        <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="btnEliminar_Click" Enabled="false" OnClientClick="return confirm('¿Desea eliminar el usuario seleccionado?');" />
        <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar / Cancelar" OnClick="btnLimpiar_Click" />
    </div>

    <asp:GridView ID="grdRegistros" runat="server" CssClass="tabla" AutoGenerateColumns="false" DataKeyNames="Id" OnSelectedIndexChanged="grdRegistros_SelectedIndexChanged" EmptyDataText="No hay usuarios registrados.">
        <Columns>
            <asp:CommandField ShowSelectButton="true" SelectText="Seleccionar" ControlStyle-CssClass="btn-seleccionar" />
            <asp:BoundField DataField="Id" HeaderText="Código" />
            <asp:BoundField DataField="Correo" HeaderText="Correo" />
            <asp:BoundField DataField="Nombre" HeaderText="Persona" />
            <asp:BoundField DataField="Rol" HeaderText="Rol" />
        </Columns>
    </asp:GridView>

</asp:Content>
