<%@ Page Title="Inicio" Language="C#" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Inicio" MasterPageFile="~/CapaPresentacion/MasterPage.master" %>

<asp:Content ID="Contenido" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <%--Placeholder dentro del masterpage--%>

    <h1>Bienvenido, <asp:Label ID="lblNombre" runat="server" /></h1>

    <p>Seleccione una opción para continuar.</p>

    <div class="accesos">
        <a href="Examen.aspx">Realizar examen</a>
        <a href="Historial.aspx">Historial de exámenes</a>

        <asp:PlaceHolder ID="AccesosAdmin" runat="server" Visible="false">
            <a href="Roles.aspx">Administrar roles</a>
            <a href="TiposPersona.aspx">Administrar tipos de persona</a>
            <a href="Personas.aspx">Administrar personas</a>
            <a href="Usuarios.aspx">Administrar usuarios</a>
            <a href="Preguntas.aspx">Administrar preguntas</a>
        </asp:PlaceHolder>
    </div>

</asp:Content>
