using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using ExamenUH.Entidades;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{

    public partial class Preguntas : PaginaAdministrador
    {
        private const int MaxRespuestas = Pregunta_logica.MaxRespuestas;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                Limpiar();
                CargarLista();
            }
        }

        private void CargarLista()
        {
            gvPreguntas.DataSource = Pregunta_logica.Listar();
            gvPreguntas.DataBind();
        }

        private void CargarRespuestas(List<cls_respuesta> respuestas)
        {
            while (respuestas.Count < MaxRespuestas)
            {
                respuestas.Add(new cls_respuesta { descripcion = "" });
            }
            repRespuestas.DataSource = respuestas;
            repRespuestas.DataBind();
        }

        private void Limpiar()
        {
            hfIdPregunta.Value = "0";
            txtPregunta.Text = "";
            lblSeleccion.Text = "Nueva pregunta";
            lblMensaje.Visible = false;
            CargarRespuestas(new List<cls_respuesta>());
        }
        private void Mostrar(string texto, bool error)
        {
            lblMensaje.Text = Server.HtmlEncode(texto);
            lblMensaje.CssClass = error ? "mensaje error" : "mensaje exito";
            lblMensaje.Visible = true;
        }

        protected void btnNueva_Click(object sender, EventArgs e)
        {
            Limpiar();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                int correcta;
                if (!int.TryParse(Request.Form["correcta"], out correcta))
                    correcta = -1;

                List<cls_respuesta> respuestas = new List<cls_respuesta>();

                for (int i = 0; i < repRespuestas.Items.Count; i++)
                {
                    RepeaterItem item = repRespuestas.Items[i];

                    cls_respuesta respuesta = new cls_respuesta();
                    respuesta.id = int.Parse(((HiddenField)item.FindControl("hfIdRespuesta")).Value);
                    respuesta.descripcion = ((TextBox)item.FindControl("txtRespuesta")).Text;
                    respuesta.correcta = i == correcta;

                    respuestas.Add(respuesta);
                }

                Pregunta_logica.Guardar(int.Parse(hfIdPregunta.Value), txtPregunta.Text, respuestas);

                Limpiar();
                CargarLista();
                Mostrar("Pregunta guardada.", false);
            }
            catch (Exception error)
            {
                Mostrar(error.Message, true);
            }
        }

        protected void gvPreguntas_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "editar" && e.CommandName != "eliminar") return;

            int id = int.Parse((string)e.CommandArgument);
            lblMensaje.Visible = false;

            if (e.CommandName == "eliminar")
            {
                Pregunta_logica.Eliminar(id);
                Limpiar();
                CargarLista();
                Mostrar("Pregunta eliminada.", false);
                return;
            }

            cls_pregunta pregunta = Pregunta_logica.Listar().Find(p => p.id == id);
            if (pregunta == null) return;

            hfIdPregunta.Value = id.ToString();
            txtPregunta.Text = pregunta.descripcion;
            lblSeleccion.Text = "Editar pregunta";
            CargarRespuestas(Pregunta_logica.ListarRespuestas(id));
        }
    }
}
