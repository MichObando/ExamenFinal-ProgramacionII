using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenFinalProgra.Entidades;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Personas : PaginaAdministrador
    {
        private int IdSeleccionado
        {
            get { return ViewState["IdSeleccionado"] == null ? 0 : (int)ViewState["IdSeleccionado"]; }
            set { ViewState["IdSeleccionado"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    CargarTipos();
                    Cargar();
                }
                catch (Exception error) { MostrarError(error); }
            }
        }

        private void CargarTipos()
        {
            ddlTipoPersona.DataSource = TipoPersonaLogica.Consultar();
            ddlTipoPersona.DataTextField = "Nombre";
            ddlTipoPersona.DataValueField = "Id";
            ddlTipoPersona.DataBind();
            ddlTipoPersona.Items.Insert(0, new ListItem("Seleccione un tipo", "0"));
        }

        private void Cargar()
        {
            grdRegistros.DataSource = PersonaLogica.Consultar();
            grdRegistros.DataBind();
        }

        private Persona LeerFormulario()
        {
            Persona registro = new Persona();
            registro.Id = IdSeleccionado;
            registro.Nombre = txtNombre.Text;
            registro.Telefono = txtTelefono.Text;
            registro.IdTipoPersona = Convert.ToInt32(ddlTipoPersona.SelectedValue);
            return registro;
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            txtNombre.Text = "";
            txtTelefono.Text = "";
            ddlTipoPersona.SelectedIndex = 0;
            grdRegistros.SelectedIndex = -1;
            lblSeleccion.Text = "Nuevo registro";
            btnAgregar.Enabled = true;
            btnModificar.Enabled = false;
            btnEliminar.Enabled = false;
        }

        private void Mostrar(string texto, bool error)
        {
            lblMensaje.Text = Server.HtmlEncode(texto);
            lblMensaje.CssClass = error ? "mensaje error" : "mensaje exito";
            lblMensaje.Visible = true;
        }

        private void MostrarError(Exception error)
        {
            Mostrar(error.Message, true);
        }

        private void FinalizarOperacion(string mensaje)
        {
            Limpiar();
            Mostrar(mensaje, false);

            try { Cargar(); }
            catch (Exception)
            {
                grdRegistros.DataSource = null;
                grdRegistros.DataBind();
                Mostrar(mensaje + " No se pudo actualizar la lista; pulse Consultar.", false);
            }
        }

        protected void btnAgregar_Click(object sender, EventArgs e)
        {
            try
            {
                PersonaLogica.Agregar(LeerFormulario());
                FinalizarOperacion("Registro agregado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try
            {
                PersonaLogica.Modificar(LeerFormulario());
                FinalizarOperacion("Registro modificado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try
            {
                PersonaLogica.Eliminar(IdSeleccionado);
                FinalizarOperacion("Registro eliminado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            Limpiar();
            lblMensaje.Visible = false;
        }

        protected void grdRegistros_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                int id = Convert.ToInt32(grdRegistros.SelectedDataKey.Value);
                Persona registro = PersonaLogica.Obtener(id);

                IdSeleccionado = registro.Id;
                txtNombre.Text = registro.Nombre;
                txtTelefono.Text = registro.Telefono;
                ddlTipoPersona.SelectedValue = registro.IdTipoPersona.ToString();

                lblSeleccion.Text = "Editando código: " + registro.Id;
                btnAgregar.Enabled = false;
                btnModificar.Enabled = true;
                btnEliminar.Enabled = true;

                lblMensaje.Visible = false;
            }
            catch (Exception error)
            {
                Limpiar();
                MostrarError(error);
            }
        }
    }
}
