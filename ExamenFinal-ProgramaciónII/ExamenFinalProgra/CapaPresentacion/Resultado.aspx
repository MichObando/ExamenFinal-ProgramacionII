
<%@ Page Title="Resultado" Language="C#" AutoEventWireup="true" CodeBehind="Resultado.aspx.cs" Inherits="ExamenFinalProgra.CapaPresentacion.Resultado" MasterPageFile="~/CapaPresentacion/MasterPage.master" %>

<asp:Content ID="Contenido" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h1>Resultado</h1>

    <h2 class="resultado-nota"><asp:Label ID="lblNota" runat="server" /></h2>

    <div class="acciones">
        <asp:Label ID="lblEstado" runat="server" />
        <asp:Label ID="lblAciertos" runat="server" CssClass="estado-respuesta" />
    </div>

    <asp:GridView ID="gvDetalle" runat="server" CssClass="tabla" AutoGenerateColumns="false">
        <Columns>
            <asp:BoundField DataField="pregunta" HeaderText="Pregunta" />
            <asp:BoundField DataField="suRespuesta" HeaderText="Su respuesta" />
            <asp:BoundField DataField="respuestaCorrecta" HeaderText="Correcta" />

            <asp:TemplateField HeaderText="¿Acertó?">
                <ItemTemplate>
                    <span class='<%# (bool)Eval("acerto") ? "estado-respuesta exito" : "estado-respuesta error" %>'><%# (bool)Eval("acerto") ? "Sí" : "No" %></span>
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>

    <div class="acciones">
        <a href="Historial.aspx" class="btn-seleccionar">Ver historial</a>
        <a href="Examen.aspx" class="btn-seleccionar">Hacer otro examen</a>
    </div>

</asp:Content>