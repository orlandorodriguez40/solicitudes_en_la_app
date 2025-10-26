class AppConfig {
  /// Cambia a `true` si estás trabajando en local (emulador Android con backend local)
  static const bool isLocal = false;

  /// URL base según el entorno
  static String get baseUrl {
    return isLocal
        ? 'http://10.0.2.2:3000' // acceso al localhost desde el emulador
        : 'https://solicitudes-backend-sfg7.onrender.com';
  }

  /// Construye el endpoint completo para una ruta dada
  static String endpoint(String path) => '$baseUrl/$path';

  /// Construye una URI completa para usar con `http.get/post/...`
  static Uri uri(String path) => Uri.parse(endpoint(path));

  /// Headers comunes para todas las peticiones
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    // 'Authorization': 'Bearer TU_TOKEN_AQUI', // si usas autenticación
  };
}
