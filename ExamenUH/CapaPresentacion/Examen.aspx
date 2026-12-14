<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Examen.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Examen" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Examen</title>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Examen</h1>
        <asp:Label ID="lblMensaje" runat="server" />

        <asp:Panel ID="pnlInicio" runat="server">
            <asp:Button ID="btnIniciar" runat="server" Text="Comenzar examen" OnClick="btnIniciar_Click" />
        </asp:Panel>

        <asp:Panel ID="pnlExamen" runat="server" Visible="false">
            <p><asp:Label ID="lblNumero" runat="server" /></p>
            <h2><asp:Label ID="lblPregunta" runat="server" /></h2>
            <asp:RadioButtonList ID="rblRespuestas" runat="server" />
            <p>
                <asp:Button ID="btnAnterior" runat="server" Text="Anterior" OnClick="btnAnterior_Click" />
                <asp:Button ID="btnSiguiente" runat="server" Text="Siguiente" OnClick="btnSiguiente_Click" />
                <asp:Button ID="btnFinalizar" runat="server" Text="Finalizar" OnClick="btnFinalizar_Click"
                    OnClientClick="return confirm('¿Terminar el examen? Las preguntas sin contestar valen 0.');" />
            </p>
        </asp:Panel>
    </form>
</body>
</html>
