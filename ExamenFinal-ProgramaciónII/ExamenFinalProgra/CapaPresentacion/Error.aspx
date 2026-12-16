<%@ Page Language="C#" %>
<%
    // Se descarta lo que la página que falló ya había generado.
    Response.Clear();
    Response.TrySkipIisCustomErrors = true;
%>
<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <title>Ocurrió un problema</title>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link runat="server" href="~/CapaPresentacion/Estilos/estilos.css" rel="stylesheet" />
</head>
<body>
    <form class="login">
        <div class="login-contenido">
            <h1>Plataforma de Exámenes</h1>
            <h2>Ocurrió un problema</h2>
            <p class="mensaje error">No fue posible completar la operación. Revise los datos ingresados e inténtelo de nuevo.</p>
            <p><a href="<%= ResolveUrl("~/CapaPresentacion/Inicio.aspx") %>">Volver al inicio</a></p>
        </div>
    </form>
</body>
</html>
