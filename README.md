# 📚 Studia

> Aplicación móvil para la gestión de tareas y actividades académicas, desarrollada con Flutter.

---

## 📖 Descripción

**Studia** es una aplicación Android diseñada para estudiantes universitarios que necesitan organizar sus materias y tareas académicas en un solo lugar. Permite registrar materias, asociarles tareas con fechas de entrega, recibir notificaciones de recordatorio y hacer seguimiento del progreso de cada materia.

La aplicación fue construida siguiendo la arquitectura **MVVM** utilizando el patrón **Provider** como gestor de estado, y **SQLite** como base de datos local.

---

## ✨ Funcionalidades

- 📌 **Gestión de Materias** — Crea, visualiza y elimina materias con colores personalizados.
- ✅ **Gestión de Tareas** — Agrega tareas a cada materia con título, fecha y hora de entrega.
- 🔔 **Notificaciones locales** — Recibe un recordatorio automático **5 horas antes** de la fecha de entrega de cada tarea.
- 📊 **Barra de progreso por materia** — Visualiza cuántas tareas has completado vs. pendientes.
- 🚦 **Indicadores de urgencia** — Cada tarea muestra si vence *hoy*, *mañana*, *en X días* o si está *vencida*, codificado con colores (🟢🟡🔴).
- 🌙 **Modo oscuro automático** — La app respeta la preferencia del sistema operativo.
- 🗂️ **Estado persistente** — Todos los datos se guardan localmente en SQLite y persisten entre sesiones.

---

## 🛠️ Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| [Flutter](https://flutter.dev/) | Framework de UI multiplataforma |
| [Dart](https://dart.dev/) | Lenguaje de programación |
| [Provider](https://pub.dev/packages/provider) | Gestión de estado (MVVM) |
| [sqflite](https://pub.dev/packages/sqflite) | Base de datos local SQLite |
| [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) | Notificaciones locales programadas |
| [google_fonts](https://pub.dev/packages/google_fonts) | Tipografía Poppins |
| [timezone](https://pub.dev/packages/timezone) | Manejo de zonas horarias para notificaciones |

---

## 🏗️ Arquitectura

```
studia/
├── lib/
│   ├── main.dart                        # Punto de entrada, inicialización
│   ├── models/
│   │   ├── materia_model.dart           # Modelo de datos: Materia
│   │   └── actividad_model.dart         # Modelo de datos: Actividad (tarea)
│   ├── db/
│   │   └── db_helper.dart               # Capa de acceso a SQLite (CRUD)
│   ├── providers/
│   │   └── app_provider.dart            # Gestor de estado global (Provider)
│   ├── services/
│   │   └── notificaciones_service.dart  # Servicio de notificaciones locales
│   ├── screens/
│   │   ├── home_screen.dart             # Pantalla principal
│   │   ├── materia_detalle_screen.dart  # Detalle de materia + tareas
│   │   └── formulario_actividad_screen.dart # Formulario nueva tarea
│   └── utils/
│       └── colors.dart                  # Paleta de colores institucionales
└── android/
    └── app/src/main/AndroidManifest.xml # Permisos y receivers de notificaciones
```

---

## 🎨 Colores institucionales

| Color | Hex | Uso |
|---|---|---|
| 🟢 Verde | `#007A3D` | Color principal, materias, énfasis |
| 🟡 Amarillo | `#FFD700` | Botones de acción, urgencia próxima |
| 🔴 Rojo | `#FF0000` | Errores, tareas urgentes / vencidas |

---

## 🚀 Instalación y ejecución

### Requisitos previos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado y configurado
- Android SDK o un dispositivo/emulador Android conectado
- Visual Studio Code con la extensión de Flutter

### Pasos

```bash
# 1. Clonar el repositorio
git clone https://github.com/TU_USUARIO/studia.git

# 2. Entrar al directorio
cd studia

# 3. Instalar dependencias
flutter pub get

# 4. Ejecutar la aplicación
flutter run
```

---

## 📱 Capturas de pantalla

> *(Agrega aquí capturas de la app una vez instalada)*

---

## 📋 Permisos de Android requeridos

| Permiso | Motivo |
|---|---|
| `POST_NOTIFICATIONS` | Enviar notificaciones locales |
| `SCHEDULE_EXACT_ALARM` | Programar recordatorios exactos |
| `USE_EXACT_ALARM` | Compatibilidad con Android 13+ |
| `RECEIVE_BOOT_COMPLETED` | Re-programar notificaciones al reiniciar el dispositivo |

---

## 👨‍💻 Autor

Desarrollado como proyecto de aplicaciones móviles.

---

## 📄 Licencia

Este proyecto es de uso académico y educativo.
