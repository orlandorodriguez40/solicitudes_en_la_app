class SolicitudResumen {
  static String cedula = '';
  static String especialidad = '';
  static String documento = '';
  static String estatus = '';

  static bool get tieneDatos =>
      cedula.isNotEmpty &&
      especialidad.isNotEmpty &&
      documento.isNotEmpty &&
      estatus.isNotEmpty;

  static void guardar({
    required String cedula,
    required String especialidad,
    required String documento,
    required String estatus,
  }) {
    SolicitudResumen.cedula = cedula;
    SolicitudResumen.especialidad = especialidad;
    SolicitudResumen.documento = documento;
    SolicitudResumen.estatus = estatus;
  }

  static void limpiar() {
    cedula = '';
    especialidad = '';
    documento = '';
    estatus = '';
  }
}
