class Estadistica {
  final int? id;
  final String titulo;
  final String descripcion;
  final int totalSolicitudes;
  final int totalEstudiantes;
  final DateTime? fecha;

  Estadistica({
    this.id,
    required this.titulo,
    required this.descripcion,
    required this.totalSolicitudes,
    required this.totalEstudiantes,
    this.fecha,
  });

  factory Estadistica.fromJson(Map<String, dynamic> json) {
    return Estadistica(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      totalSolicitudes: json['total_solicitudes'] ?? 0,
      totalEstudiantes: json['total_estudiantes'] ?? 0,
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'total_solicitudes': totalSolicitudes,
      'total_estudiantes': totalEstudiantes,
    };
  }
}
