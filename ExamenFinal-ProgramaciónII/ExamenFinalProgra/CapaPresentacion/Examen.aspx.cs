using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI.WebControls;
using ExamenFinalProgra.Entidades;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Examen : PaginaUsuario
    {
        // El intento actual vive en la sesión de cada usuario; la posición, en la página.
        private int IdIntento
        {
            get { return Session["idIntento"] == null ? 0 : (int)Session["idIntento"]; }
            set { Session["idIntento"] = value; }
        }

        private int Posicion
        {
            get { return ViewState["posicion"] == null ? 0 : (int)ViewState["posicion"]; }
            set { ViewState["posicion"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && IdIntento != 0)
            {
                try
                {
                    Mostrar(Examen_logica.Preguntas(IdIntento));
                }
                catch (Exception error)
                {
                    MostrarError(error);
                }
            }
        }

        private void MostrarError(Exception error)
        {
            lblMensaje.Text = Server.HtmlEncode(ValidacionesCrud.MensajeError(error));
            lblMensaje.Visible = true;
        }

        protected void btnIniciar_Click(object sender, EventArgs e)
        {
            try
            {
                int id = Examen_logica.Iniciar(IdUsuario);
                List<cls_pregunta> preguntas = Examen_logica.Preguntas(id);
                if (preguntas.Count == 0)
                {
                    lblMensaje.Text = "Todavía no hay preguntas para hacer el examen.";
                    lblMensaje.Visible = true;
                    return;
                }
                IdIntento = id;
                Posicion = 0;
                lblMensaje.Visible = false;
                Mostrar(preguntas);
            }
            catch (Exception error)
            {
                MostrarError(error);
            }
        }

        private void Mostrar(List<cls_pregunta> preguntas)
        {
            if (preguntas.Count == 0) return;
            Posicion = Math.Max(0, Math.Min(Posicion, preguntas.Count - 1));
            cls_pregunta actual = preguntas[Posicion];

            pnlInicio.Visible = false;
            pnlExamen.Visible = true;
            lblNumero.Text = "Pregunta " + (Posicion + 1) + " de " + preguntas.Count;
            lblPregunta.Text = HttpUtility.HtmlEncode(actual.descripcion);

            rblRespuestas.Items.Clear();
            foreach (cls_respuesta r in Pregunta_logica.ListarRespuestas(actual.id))
            {
                ListItem item = new ListItem(HttpUtility.HtmlEncode(r.descripcion), r.id.ToString());
                item.Selected = r.id == actual.idRespuestaElegida;
                rblRespuestas.Items.Add(item);
            }

            btnAnterior.Enabled = Posicion > 0;
            btnSiguiente.Enabled = Posicion < preguntas.Count - 1;
        }

        private List<cls_pregunta> GuardarActual()
        {
            List<cls_pregunta> preguntas = Examen_logica.Preguntas(IdIntento);
            if (rblRespuestas.SelectedValue != "" && Posicion < preguntas.Count)
            {
                int elegida = int.Parse(rblRespuestas.SelectedValue);
                Examen_logica.GuardarEleccion(IdIntento, preguntas[Posicion].id, elegida);
                preguntas[Posicion].idRespuestaElegida = elegida;
            }
            return preguntas;
        }

        private void Mover(int paso)
        {
            if (IdIntento == 0)
            {
                Response.Redirect("Examen.aspx");
                return;
            }
            try
            {
                List<cls_pregunta> preguntas = GuardarActual();
                Posicion += paso;
                lblMensaje.Visible = false;
                Mostrar(preguntas);
            }
            catch (Exception error)
            {
                MostrarError(error);
            }
        }

        protected void btnAnterior_Click(object sender, EventArgs e)
        {
            Mover(-1);
        }

        protected void btnSiguiente_Click(object sender, EventArgs e)
        {
            Mover(1);
        }

        protected void btnFinalizar_Click(object sender, EventArgs e)
        {
            int id = IdIntento;
            if (id == 0)
            {
                Response.Redirect("Examen.aspx");
                return;
            }
            try
            {
                GuardarActual();
                Examen_logica.Finalizar(id);
            }
            catch (Exception error)
            {
                MostrarError(error);
                return;
            }
            Session.Remove("idIntento");
            Response.Redirect("Resultado.aspx?id=" + id);
        }
    }
}
