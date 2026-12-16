
<%@ Page Title="Preguntas" Language="C#" AutoEventWireup="true" CodeBehind="Preguntas.aspx.cs" Inherits="ExamenFinalProgra.CapaPresentacion.Preguntas" MasterPageFile="~/CapaPresentacion/MasterPage.master" %>

<asp:Content ID="Contenido" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h1>Preguntas</h1>

    <asp:Label ID="lblMensaje" runat="server" CssClass="mensaje" Visible="false" />
    <asp:Label ID="lblSeleccion" runat="server" CssClass="estado-registro" Text="Nueva pregunta" />

    <asp:HiddenField ID="hfIdPregunta" runat="server" Value="0" />

    <div class="campo">
        <asp:Label runat="server" AssociatedControlID="txtPregunta" Text="Pregunta:" />
        <asp:TextBox ID="txtPregunta" runat="server" ValidateRequestMode="Disabled" MaxLength="300" Width="90%" placeholder="Obligatorio, máximo 300 caracteres" />
    </div>

    <p>Respuestas (marque la correcta y deje vacías las que no use):</p>

    <asp:Repeater ID="repRespuestas" runat="server">
        <ItemTemplate>
            <div class="campo opcion-respuesta">
                <asp:HiddenField ID="hfIdRespuesta" runat="server" Value='<%# Eval("id") %>' />
                <input type="radio" name="correcta" value="<%# Container.ItemIndex %>" <%# (bool)Eval("correcta") ? "checked" : "" %> />
                <asp:TextBox ID="txtRespuesta" runat="server" ValidateRequestMode="Disabled" MaxLength="200" Width="75%" Text='<%# Eval("descripcion") %>' placeholder="Escriba una respuesta" />
            </div>
        </ItemTemplate>
    </asp:Repeater>

    <div class="acciones">
        <asp:Button ID="btnGuardar" runat="server" Text="Guardar" OnClick="btnGuardar_Click" />
        <asp:Button ID="btnNueva" runat="server" Text="Limpiar / Cancelar" OnClick="btnNueva_Click" />
    </div>

    <asp:GridView ID="gvPreguntas" runat="server" CssClass="tabla" AutoGenerateColumns="false" DataKeyNames="id" OnRowCommand="gvPreguntas_RowCommand" EmptyDataText="Todavía no hay preguntas.">
        <Columns>
            <asp:BoundField DataField="descripcion" HeaderText="Pregunta" />
            <asp:TemplateField HeaderText="Acciones">
                <ItemTemplate>
                    <div class="acciones-tabla">
                        <asp:LinkButton runat="server" CssClass="btn-seleccionar" Text="Editar" CommandName="editar" CommandArgument='<%# Eval("id") %>' />
                        <asp:LinkButton runat="server" CssClass="btn-seleccionar" Text="Eliminar" CommandName="eliminar" CommandArgument='<%# Eval("id") %>' OnClientClick="return confirm('¿Eliminar esta pregunta?');" />
                    </div>
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>

</asp:Content>