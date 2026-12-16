<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Historial.aspx.cs" Inherits="ExamenFinalProgra.CapaPresentacion.Historial" MasterPageFile="~/CapaPresentacion/MasterPage.master" %>

<asp:Content ID="Contenido" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h1>Historial de exámenes</h1>

    <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje error" Visible="false" />

    <asp:GridView ID="gvHistorial" runat="server" CssClass="tabla" AutoGenerateColumns="false" EmptyDataText="Todavía no ha hecho ningún examen.">
        <Columns>
            <asp:BoundField DataField="usuario" HeaderText="Usuario" />
            <asp:BoundField DataField="fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            <asp:BoundField DataField="nota" HeaderText="Nota" DataFormatString="{0:0.##}" />
            <asp:HyperLinkField Text="Ver detalle" DataNavigateUrlFields="id" DataNavigateUrlFormatString="Resultado.aspx?id={0}" ControlStyle-CssClass="btn-seleccionar" />
        </Columns>
    </asp:GridView>

    <p><a href="Examen.aspx" class="btn-seleccionar">Hacer un examen</a></p>

</asp:Content>
