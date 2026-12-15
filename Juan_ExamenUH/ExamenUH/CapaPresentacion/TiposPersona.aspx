<%@ Page Title="Tipos de persona" Language="C#" MasterPageFile="~/CapaPresentacion/Crud.master" AutoEventWireup="true" CodeBehind="TiposPersona.aspx.cs" Inherits="ExamenUH.CapaPresentacion.TiposPersona" %>
<asp:Content ID="Contenido" ContentPlaceHolderID="ContenidoPrincipal" runat="server">
    <h1>Tipos de persona</h1>
    <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje" role="status" Visible="false" />
    <asp:Label ID="lblSeleccion" runat="server" Text="Nuevo registro" />
    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="txtNombre" ValidateRequestMode="Disabled" Text="Nombre (obligatorio, máximo 30 caracteres)" />
        <asp:TextBox ID="txtNombre" ValidateRequestMode="Disabled" runat="server" MaxLength="30" />
    </div>
    <div class="acciones">
        <asp:Button ID="btnAgregar" runat="server" Text="Agregar" OnClick="btnAgregar_Click" />
        <asp:Button ID="btnConsultar" runat="server" Text="Consultar" OnClick="btnConsultar_Click" />
        <asp:Button ID="btnModificar" runat="server" Text="Guardar cambios" OnClick="btnModificar_Click" Enabled="false" />
        <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="btnEliminar_Click" Enabled="false" OnClientClick="return confirm('¿Desea eliminar el registro seleccionado?');" />
        <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar / Cancelar" OnClick="btnLimpiar_Click" />
    </div>
    <asp:GridView ID="grdRegistros" runat="server" CssClass="tabla" AutoGenerateColumns="false"
        DataKeyNames="Id" OnSelectedIndexChanged="grdRegistros_SelectedIndexChanged" EmptyDataText="No hay registros.">
        <Columns>
            <asp:CommandField ShowSelectButton="true" SelectText="Seleccionar" />
            <asp:BoundField DataField="Id" HeaderText="Código" />
            <asp:BoundField DataField="Nombre" HeaderText="Nombre" HtmlEncode="true" />
        </Columns>
    </asp:GridView>
</asp:Content>

