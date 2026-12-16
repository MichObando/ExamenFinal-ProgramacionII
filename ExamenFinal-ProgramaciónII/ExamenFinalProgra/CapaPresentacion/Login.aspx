
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="ExamenFinalProgra.CapaPresentacion.Login" %>

<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <title>Iniciar sesión</title>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link runat="server" href="~/CapaPresentacion/Estilos/estilos.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server" class="login">

        <div class="login-contenido">

            <h1>Plataforma de Exámenes</h1>
            <h2>Iniciar sesión</h2>

            <div class="campo">
                <asp:Label ID="lblCorreo" runat="server" AssociatedControlID="txtCorreo" Text="Correo:" />
                <asp:TextBox ID="txtCorreo" runat="server" ValidateRequestMode="Disabled" MaxLength="100" TextMode="Email" placeholder="ejemplo@correo.com" 
                    oninvalid="this.setCustomValidity('Ingrese un correo electrónico válido.')" oninput="this.setCustomValidity('')" />
                    <%-- Mensaje en español en lugar del que trae el navegador. --%>
            </div>

            <div class="campo">
                <asp:Label ID="lblClave" runat="server" AssociatedControlID="txtClave" Text="Contraseña:" />
                <asp:TextBox ID="txtClave" runat="server" ValidateRequestMode="Disabled" TextMode="Password" MaxLength="100" placeholder="Ingrese su contraseña" />
            </div>

            <asp:Button ID="btnIngresar" runat="server" Text="Iniciar sesión" OnClick="btnIngresar_Click" />

            <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje error" Visible="false" />

        </div>

    </form>
</body>
</html>