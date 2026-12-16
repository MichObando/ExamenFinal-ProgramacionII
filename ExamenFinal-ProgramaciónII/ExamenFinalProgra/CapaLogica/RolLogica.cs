using ExamenFinalProgra.Entidades;
using System;
using System.Collections.Generic;
using ExamenFinalProgra.CapaDatos;

namespace ExamenFinalProgra.CapaLogica
{
    public static class RolLogica
    {
        public static List<Rol> Consultar()
        {
            return RolDatos.Consultar(0);
        }

        public static Rol Obtener(int id)
        {
            ValidacionesCrud.ValidarId(id);
            List<Rol> registros = RolDatos.Consultar(id);

            if (registros.Count == 0)
                throw new ErrorValidacionCrud("El registro ya no existe. Consulte nuevamente.");

            return registros[0];
        }

        public static void Agregar(Rol registro)
        {
            Validar(registro);
            RolDatos.Agregar(registro);
        }

        public static void Modificar(Rol registro)
        {
            Validar(registro);
            ValidacionesCrud.ValidarId(registro.Id);
            RolDatos.Modificar(registro);
        }

        public static void Eliminar(int id)
        {
            ValidacionesCrud.ValidarId(id);
            RolDatos.Eliminar(id);
        }

        private static void Validar(Rol registro)
        {
            if (registro == null)
                throw new ErrorValidacionCrud("Debe indicar los datos del registro.");

            registro.Nombre = ValidacionesCrud.ValidarNombre(registro.Nombre, 50);
        }
    }
}