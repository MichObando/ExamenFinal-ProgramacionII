using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using ExamenUH.CapaDatos;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    // PENDIENTE: cuando Michelle defina los roles, dejar entrar aquí solo al administrador.
    public partial class Preguntas : PaginaUsuario
    {
        private const int MaxRespuestas = 4;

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
            litTitulo.Text = "Nueva pregunta";
            CargarRespuestas(new List<cls_respuesta>());
        }

        protected void btnNueva_Click(object sender, EventArgs e)
        {
            lblMensaje.Text = "";
            Limpiar();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            string pregunta = txtPregunta.Text.Trim();
            int correcta;
            if (!int.TryParse(Request.Form["correcta"], out correcta)) correcta = -1;

            int escritas = 0;
            bool correctaConTexto = false;
            for (int i = 0; i < repRespuestas.Items.Count; i++)
            {
                if (((TextBox)repRespuestas.Items[i].FindControl("txtRespuesta")).Text.Trim() == "") continue;
                escritas++;
                if (i == correcta) correctaConTexto = true;
            }
            if (pregunta == "" || escritas < 2 || !correctaConTexto)
            {
                lblMensaje.Text = "Escriba la pregunta, al menos 2 respuestas y marque cuál es la correcta.";
                return;
            }

            int idPregunta = Pregunta_logica.Guardar(int.Parse(hfIdPregunta.Value), pregunta);
            for (int i = 0; i < repRespuestas.Items.Count; i++)
            {
                RepeaterItem item = repRespuestas.Items[i];
                int idRespuesta = int.Parse(((HiddenField)item.FindControl("hfIdRespuesta")).Value);
                string texto = ((TextBox)item.FindControl("txtRespuesta")).Text.Trim();

                if (texto != "")
                {
                    Pregunta_logica.GuardarRespuesta(new cls_respuesta
                    {
                        id = idRespuesta,
                        idPregunta = idPregunta,
                        descripcion = texto,
                        correcta = i == correcta
                    });
                }
                else if (idRespuesta != 0)
                {
                    Pregunta_logica.EliminarRespuesta(idRespuesta);
                }
            }

            Limpiar();
            CargarLista();
            lblMensaje.Text = "Pregunta guardada.";
        }

        protected void gvPreguntas_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "editar" && e.CommandName != "eliminar") return;

            int id = int.Parse((string)e.CommandArgument);
            lblMensaje.Text = "";

            if (e.CommandName == "eliminar")
            {
                Pregunta_logica.Eliminar(id);
                Limpiar();
                CargarLista();
                lblMensaje.Text = "Pregunta eliminada.";
                return;
            }

            cls_pregunta pregunta = Pregunta_logica.Listar().Find(p => p.id == id);
            if (pregunta == null) return;

            hfIdPregunta.Value = id.ToString();
            txtPregunta.Text = pregunta.descripcion;
            litTitulo.Text = "Editar pregunta";
            CargarRespuestas(Pregunta_logica.ListarRespuestas(id));
        }
    }
}
