# VESPERA — App de Streaming de Películas

Proyecto desarrollado en **Flutter** enfocado en el diseño de interfaz gráfica (UI) y la navegación entre pantallas para una aplicación de streaming de películas. *(Por ahora es una plantilla visual sin backend ni lógica real).*

## Flujo de pantallas
1. **Bienvenida (`bienvenidaScreen.dart`):** Pantalla inicial con fondo cinematográfico, presentación de la app y botones de acceso (*Comenzar* e *Iniciar sesión*).
2. **Autenticación (`authScreen.dart`):** Formularios de inicio de sesión y registro con selector de pestañas e inputs estilizados.
3. **Catálogo (`catalogoScreen.dart`):** *(En construcción)* Vista principal con películas agrupadas por categorías y scroll horizontal/vertical.
4. **Reproductor (`reproductorScreen.dart`):** *(Pendiente)* Interfaz simulada de reproducción con controles y menú de ajustes.

## Estructura del proyecto
```text
lib/
├── main.dart
├── theme/
│   └── appTheme.dart           # Paleta de colores y estilos globales
├── models/
│   └── pelicula.dart           # Modelo y datos de prueba
├── navigations/
│   └── myDrawer.dart           # Menú lateral de navegación
└── screens/
    ├── bienvenidaScreen.dart   # Parte 1
    ├── authScreen.dart         # Parte 1
    ├── catalogoScreen.dart     # Parte 2
    └── reproductorScreen.dart  # Parte 2
