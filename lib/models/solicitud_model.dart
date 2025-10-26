class SolicitudModel {
  final String cedula;
  final String nombres;
  final String documentoDescripcion;
  final String especialidadDescripcion;
  final String estatusDescripcion;
  final String fechaSolicitud;
  final String? observacion;

  SolicitudModel({
    required this.cedula,
    required this.nombres,
    required this.documentoDescripcion,
    required this.especialidadDescripcion,
    required this.estatusDescripcion,
    required this.fechaSolicitud,
    this.observacion,
  });

  factory SolicitudModel.fromJson(Map<String, dynamic> json) {
    return SolicitudModel(
      cedula: json['estudiante']?['cedula'] ?? '',
      nombres: json['estudiante']?['nombres'] ?? '',
      documentoDescripcion: json['documento']?['descripcion'] ?? '',
      especialidadDescripcion: json['especialidad']?['descripcion'] ?? '',
      estatusDescripcion: json['estatus']?['descripcion'] ?? '',
      fechaSolicitud: json['fecha_solicitud'] ?? '',
      observacion: json['observacion'],
    );
  }
}
