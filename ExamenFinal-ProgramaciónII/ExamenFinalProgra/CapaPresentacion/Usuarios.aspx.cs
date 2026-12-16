using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenFinalProgra.Entidades;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Usuarios : PaginaAdministrador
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
                    CargarListas();
                    Cargar();
                }
                catch (Exception error) { MostrarError(error); }
            }
        }

        private void CargarListas()
        {
            ddlPersona.DataSource = PersonaLogica.Consultar();
            ddlPersona.DataTextField = "Nombre";
            ddlPersona.DataValueField = "Id";
            ddlPersona.DataBind();
            ddlPersona.Items.Insert(0, new ListItem("Seleccione una persona", "0"));

            ddlRol.DataSource = RolLogica.Consultar();
            ddlRol.DataTextField = "Nombre";
            ddlRol.DataValueField = "Id";
            ddlRol.DataBind();
            ddlRol.Items.Insert(0, new ListItem("Seleccione un rol", "0"));
        }

        private void Cargar()
        {
            grdRegistros.DataSource = UsuarioLogica.Consultar();
            grdRegistros.DataBind();
        }

        private Usuario LeerFormulario()
        {
            Usuario registro = new Usuario();
            registro.Id = IdSeleccionado;
            registro.Correo = txtCorreo.Text;
            registro.IdPersona = Convert.ToInt32(ddlPersona.SelectedValue);
            registro.IdRol = Convert.ToInt32(ddlRol.SelectedValue);
            return registro;
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            txtCorreo.Text = "";
            txtClave.Text = "";
            ddlPersona.SelectedIndex = 0;
            ddlRol.SelectedIndex = 0;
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
                UsuarioLogica.Agregar(LeerFormulario(), txtClave.Text);
                FinalizarOperacion("Registro agregado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnModificar_Click(object sender, EventArgs e)
        {
            try
            {
                UsuarioLogica.Modificar(LeerFormulario(), txtClave.Text);
                FinalizarOperacion("Registro modificado correctamente.");
            }
            catch (Exception error) { MostrarError(error); }
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            try
            {
                UsuarioLogica.Eliminar(IdSeleccionado, IdUsuario);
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
                Usuario registro = UsuarioLogica.Obtener(id);

                IdSeleccionado = registro.Id;
                txtCorreo.Text = registro.Correo;
                txtClave.Text = "";
                ddlPersona.SelectedValue = registro.IdPersona.ToString();
                ddlRol.SelectedValue = registro.IdRol.ToString();

                lblSeleccion.Text = "Editando código: " + registro.Id;
                btnAgregar.Enabled = false;
                btnModificar.Enabled = true;
                btnEliminar.Enabled = registro.Id != IdUsuario;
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
