using System;
using ExamenUH.Entidades;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    public partial class TiposPersona : PaginaCrud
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
                try { Cargar(); }
                catch (Exception error) { MostrarError(error); }
            }
        }

        private void Cargar()
        {
            grdRegistros.DataSource = TipoPersonaLogica.Consultar();
            grdRegistros.DataBind();
        }

        private TipoPersona LeerFormulario()
        {
            TipoPersona registro = new TipoPersona();
            registro.Id = IdSeleccionado;
            registro.Nombre = txtNombre.Text;
            return registro;
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            txtNombre.Text = "";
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
            Mostrar(ValidacionesCrud.MensajeError(error), true);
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
                TipoPersonaLogica.Agregar(LeerFormulario());
                FinalizarOperacion("Registro agregado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try
            {
                TipoPersonaLogica.Modificar(LeerFormulario());
                FinalizarOperacion("Registro modificado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try
            {
                TipoPersonaLogica.Eliminar(IdSeleccionado);
                FinalizarOperacion("Registro eliminado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            try
            {
                Limpiar();
                Cargar();
                Mostrar("Consulta actualizada.", false);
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
                TipoPersona registro = TipoPersonaLogica.Obtener(id);
                IdSeleccionado = registro.Id;
                txtNombre.Text = registro.Nombre;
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

