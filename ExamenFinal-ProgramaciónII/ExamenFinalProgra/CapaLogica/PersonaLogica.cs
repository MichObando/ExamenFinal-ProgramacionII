using ExamenFinalProgra.Entidades;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using ExamenFinalProgra.CapaDatos;

namespace ExamenFinalProgra.CapaLogica
{
    public static class PersonaLogica
    {
        public static List<Persona> Consultar()
        {
            return PersonaDatos.Consultar(0);
        }

        public static Persona Obtener(int id)
        {
            ValidacionesCrud.ValidarId(id);
            List<Persona> registros = PersonaDatos.Consultar(id);

            if (registros.Count == 0)
                throw new ErrorValidacionCrud("El registro ya no existe. Consulte nuevamente.");

            return registros[0];
        }

        public static void Agregar(Persona registro)
        {
            Validar(registro);
            PersonaDatos.Agregar(registro);
        }

        public static void Modificar(Persona registro)
        {
            Validar(registro);
            ValidacionesCrud.ValidarId(registro.Id);
            PersonaDatos.Modificar(registro);
        }

        public static void Eliminar(int id)
        {
            ValidacionesCrud.ValidarId(id);
            PersonaDatos.Eliminar(id);
        }

        private static void Validar(Persona registro)
        {
            if (registro == null)
                throw new ErrorValidacionCrud("Debe indicar los datos del registro.");
            registro.Nombre = ValidacionesCrud.ValidarNombre(registro.Nombre, 50);
            
            if (registro.Telefono == null) registro.Telefono = "";
            registro.Telefono = registro.Telefono.Trim();
            
            if (registro.Telefono != "" && !Regex.IsMatch(registro.Telefono, @"^[0-9 \-]{1,15}$"))
                throw new ErrorValidacionCrud("El teléfono solo admite números, espacios y guiones (máximo 15).");
            
            if (registro.IdTipoPersona <= 0)
                throw new ErrorValidacionCrud("Seleccione el tipo de persona.");
        }
    }
}
