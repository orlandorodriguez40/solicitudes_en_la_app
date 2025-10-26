class AppConfig {
  // Cambia a true si estás probando localmente con Android Emulator
  static const bool isLocal = false;

  // URL base del backend según entorno
  static String get baseUrl {
    return isLocal
        ? 'http://10.0.2.2:3000'
        : 'https://solicitudes-backend-sfg7.onrender.com';
  }

  // Construye endpoint completo a partir del path
  static String endpoint(String path) => '$baseUrl/$path';
}
