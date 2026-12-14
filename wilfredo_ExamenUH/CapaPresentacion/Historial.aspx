<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Historial.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Historial" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Historial</title>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Historial de exámenes</h1>
        <asp:GridView ID="gvHistorial" runat="server" AutoGenerateColumns="false" EmptyDataText="Todavía no ha hecho ningún examen.">
            <Columns>
                <asp:BoundField DataField="fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                <asp:BoundField DataField="nota" HeaderText="Nota" DataFormatString="{0:0.##}" />
                <asp:HyperLinkField Text="Ver detalle" DataNavigateUrlFields="id" DataNavigateUrlFormatString="Resultado.aspx?id={0}" />
            </Columns>
        </asp:GridView>
        <p><a href="Examen.aspx">Hacer un examen</a></p>
    </form>
</body>
</html>
