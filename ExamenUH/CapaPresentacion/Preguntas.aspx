<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Preguntas.aspx.cs" Inherits="ExamenUH.CapaPresentacion.Preguntas" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Preguntas</title>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Preguntas</h1>
        <asp:Label ID="lblMensaje" runat="server" />

        <h2><asp:Literal ID="litTitulo" runat="server" Text="Nueva pregunta" /></h2>
        <asp:HiddenField ID="hfIdPregunta" runat="server" Value="0" />
        <p>Pregunta:<br />
            <asp:TextBox ID="txtPregunta" runat="server" MaxLength="200" Width="90%" />
        </p>
        <p>Respuestas (marque la correcta; deje vacías las que no use):</p>
        <asp:Repeater ID="repRespuestas" runat="server">
            <ItemTemplate>
                <div>
                    <asp:HiddenField ID="hfIdRespuesta" runat="server" Value='<%# Eval("id") %>' />
                    <input type="radio" name="correcta" value="<%# Container.ItemIndex %>" <%# (bool)Eval("correcta") ? "checked" : "" %> />
                    <asp:TextBox ID="txtRespuesta" runat="server" MaxLength="200" Width="75%" Text='<%# Eval("descripcion") %>' />
                </div>
            </ItemTemplate>
        </asp:Repeater>
        <p>
            <asp:Button ID="btnGuardar" runat="server" Text="Guardar" OnClick="btnGuardar_Click" />
            <asp:Button ID="btnNueva" runat="server" Text="Limpiar" OnClick="btnNueva_Click" />
        </p>

        <asp:GridView ID="gvPreguntas" runat="server" AutoGenerateColumns="false" DataKeyNames="id"
            OnRowCommand="gvPreguntas_RowCommand" EmptyDataText="Todavía no hay preguntas.">
            <Columns>
                <asp:BoundField DataField="descripcion" HeaderText="Pregunta" />
                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:LinkButton runat="server" Text="Editar" CommandName="editar" CommandArgument='<%# Eval("id") %>' />
                        <asp:LinkButton runat="server" Text="Eliminar" CommandName="eliminar" CommandArgument='<%# Eval("id") %>'
                            OnClientClick="return confirm('¿Eliminar esta pregunta?');" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </form>
</body>
</html>
