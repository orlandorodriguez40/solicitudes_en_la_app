# 📱 Solicitudes en la App

Aplicación Flutter desarrollada para gestionar solicitudes académicas de estudiantes. Conecta a un backend en Node.js + PostgreSQL desplegado en Render, ofreciendo una experiencia profesional, rápida y fácil de usar.

---

## 🚀 Tecnologías utilizadas

- Flutter 3.x
- Dart
- Provider (gestión de estado)
- HTTP (conexión al backend)
- Logger (registro profesional en producción)
- Android Studio (emulador y pruebas)
- Render (backend remoto)

---

## 📁 Estructura del proyecto

solicitudes_en_la_app/ ├── lib/ │ ├── main.dart │ ├── config.dart # Configuración local/remota │ ├── models/ # Modelos de datos │ ├── services/ # Lógica de conexión HTTP │ ├── screens/ # Pantallas principales │ ├── widgets/ # Componentes reutilizables │ ├── theme/ # Estilos globales │ └── utils/logger.dart # Logger centralizado para producción ├── assets/ │ └── images/ # Imágenes y recursos ├── pubspec.yaml └── README.md


---

## ⚙️ Configuración inicial

1. Clona el repositorio:

```bash
git clone https://github.com/orlandorodriguez40/solicitudes_app.git
cd solicitudes_app