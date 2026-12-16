using ExamenFinalProgra.Entidades;
using System;
using System.Collections.Generic;
using ExamenFinalProgra.CapaDatos;

namespace ExamenFinalProgra.CapaLogica
{
    public static class TipoPersonaLogica
    {
        public static List<TipoPersona> Consultar()
        {
            return TipoPersonaDatos.Consultar(0);
        }

        public static TipoPersona Obtener(int id)
        {
            ValidacionesCrud.ValidarId(id);
            List<TipoPersona> registros = TipoPersonaDatos.Consultar(id);

            if (registros.Count == 0)
                throw new ErrorValidacionCrud("El registro ya no existe. Consulte nuevamente.");

            return registros[0];
        }

        public static void Agregar(TipoPersona registro)
        {
            Validar(registro);
            TipoPersonaDatos.Agregar(registro);
        }

        public static void Modificar(TipoPersona registro)
        {
            Validar(registro);
            ValidacionesCrud.ValidarId(registro.Id);
            TipoPersonaDatos.Modificar(registro);
        }

        public static void Eliminar(int id)
        {
            ValidacionesCrud.ValidarId(id);
            TipoPersonaDatos.Eliminar(id);
        }

        private static void Validar(TipoPersona registro)
        {
            if (registro == null)
                throw new ErrorValidacionCrud("Debe indicar los datos del registro.");

            registro.Nombre = ValidacionesCrud.ValidarNombre(registro.Nombre, 30);
        }
    }
}