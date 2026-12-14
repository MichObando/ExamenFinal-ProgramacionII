<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Resultado.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Resultado" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Resultado</title>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Resultado</h1>
        <h2><asp:Label ID="lblNota" runat="server" /></h2>
        <asp:GridView ID="gvDetalle" runat="server" AutoGenerateColumns="false">
            <Columns>
                <asp:BoundField DataField="pregunta" HeaderText="Pregunta" />
                <asp:BoundField DataField="suRespuesta" HeaderText="Su respuesta" />
                <asp:BoundField DataField="respuestaCorrecta" HeaderText="Correcta" />
                <asp:TemplateField HeaderText="¿Acertó?">
                    <ItemTemplate><%# (bool)Eval("acerto") ? "Sí" : "No" %></ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
        <p><a href="Historial.aspx">Ver historial</a> | <a href="Examen.aspx">Hacer otro examen</a></p>
    </form>
</body>
</html>
