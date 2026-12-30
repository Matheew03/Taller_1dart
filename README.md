# VESPERA — App de Streaming de Películas

Aplicación de streaming desarrollada en **Flutter** y **Firebase** para Android y Web. Incluye autenticación de usuarios, catálogo dinámico en tiempo real con **Cloud Firestore**, gestión de favoritos (*Mi lista*), progreso de visualización (*Continuar viendo*) y reproducción de video real con `video_player`.

## Funcionalidades principales

- **Bienvenida (`bienvenidaScreen.dart`):** pantalla inicial con identidad visual oscura (`#0B0D12`, `#161922`, `#E51937`) y accesos directos a registro e inicio de sesión.
- **Autenticación (`authScreen.dart`):** registro e inicio de sesión con correo y contraseña mediante **Firebase Authentication**, selección de plan en el registro (`Estándar` / `Premium · 4K HDR`), validaciones y mensajes de error en español.
- **Rutas protegidas (`main.dart`):** `AuthGate` decide la vista inicial según el estado de sesión y redirige automáticamente si alguien intenta abrir `/catalogo`, `/mi-lista` o `/reproductor` sin haber iniciado sesión.
- **Catálogo en tiempo real (`catalogoScreen.dart`):**
  - Carga las películas desde Cloud Firestore (con cargador inicial temporal si la colección está vacía).
  - Buscador rápido en memoria por título o categoría.
  - Secciones dinámicas de **Continuar viendo** (con barra de progreso), **Mi lista** y filas por categoría con vista en cuadrícula.
- **Menú lateral (`myDrawer.dart`):** muestra el nombre, plan y perfil real del usuario autenticado, acceso rápido a *Mi lista*, *Continuar viendo* y cierre de sesión real.
- **Reproductor (`reproductorScreen.dart`):**
  - Portada de la película visible antes de presionar *Play*.
  - Reproducción real compatible con Android y Web (`video_player`) con controles de play/pausa, barra de progreso arrastrable, `±10s`, volumen/silencio y selector de velocidad real (`0.5x`, `1x`, `1.5x`, `2x`).
  - Calidad y subtítulos marcados como preferencias/demo de interfaz.
  - Guardado y recuperación automática del progreso en Firestore.
  - Botón **Ver tráiler oficial en YouTube** (`url_launcher`) usando `trailerUrl` si existe o búsqueda directa del tráiler oficial.

## Tecnologías y paquetes

- **Flutter** (compatible con Android y Web / Edge)
- `firebase_core` — inicialización de Firebase
- `firebase_auth` — autenticación con correo y contraseña
- `cloud_firestore` — base de datos en tiempo real
- `video_player` — reproducción de video `.mp4` por red
- `url_launcher` — apertura del tráiler oficial en navegador o app externa

## Estructura del proyecto

```text
lib/
├── main.dart                     # Inicialización Firebase, AuthGate y rutas nombradas
├── firebase_options.dart         # Archivo local ignorado en Git (configuración Firebase)
├── theme/
│   └── appTheme.dart             # Paleta de colores oscura y estilos reutilizables
├── models/
│   ├── pelicula.dart             # Modelo Pelicula (fromMap/toMap) y catálogo semilla
│   ├── usuario_perfil.dart       # Modelo del perfil privado en Firestore
│   └── progreso_pelicula.dart    # Modelo de progreso para Continuar viendo
├── services/
│   ├── auth_service.dart         # Auth + creación/lectura de perfil y errores en español
│   └── catalogo_service.dart     # Catálogo, seed inicial, favoritos y progreso
├── navigations/
│   └── myDrawer.dart             # Menú lateral con datos reales del usuario
└── screens/
    ├── bienvenidaScreen.dart     # Pantalla de bienvenida
    ├── authScreen.dart           # Login y registro
    ├── catalogoScreen.dart       # Catálogo, búsqueda, favoritos y categorías
    └── reproductorScreen.dart    # Reproductor real, portada previa y enlace a tráiler
```

## Estructura de Cloud Firestore

- `peliculas/{peliculaId}`: `titulo`, `categoria`, `imagen`, `banner` *(opcional)*, `anio`, `duracion`, `calificacion`, `sinopsis`, `videoUrl`, `trailerUrl` *(opcional)*.
- `usuarios/{uid}`: `nombre`, `correo`, `plan`, `creadoEn` *(solo lectura/edición por su dueño)*.
- `usuarios/{uid}/favoritos/{peliculaId}`: `peliculaId`, `titulo`, `imagen`, `agregadoEn`.
- `usuarios/{uid}/progreso/{peliculaId}`: `peliculaId`, `posicionSegundos`, `duracionSegundos`, `actualizadoEn`.

> **Nota sobre videos y almacenamiento:** Cloud Storage para Firebase requiere plan con facturación (**Blaze**). Para mantener el proyecto gratuito en el plan **Spark**, las películas almacenan URLs HTTPS `.mp4` públicas de prueba verificadas en Firestore, junto con el enlace al tráiler oficial en YouTube.

> **Seguridad:** las reglas de Firestore restringen `usuarios/{uid}` (y sus subcolecciones `favoritos` y `progreso`) únicamente al usuario autenticado dueño del documento. `peliculas` es de solo lectura para usuarios autenticados.

## Cómo clonar y ejecutar el proyecto (trabajo en equipo)

Por seguridad (repositorio público), estos 2 archivos locales están incluidos en `.gitignore` y **no** se suben a GitHub:
- `lib/firebase_options.dart`
- `android/app/google-services.json`

### Requisitos previos
- Flutter SDK instalado y configurado en el `PATH`.
- Microsoft Edge (para pruebas Web) o emulador/dispositivo físico Android.
- En **Windows**, si Flutter solicita soporte de *symlinks* para plugins, activar **Modo para desarrolladores**:
  ```powershell
  start ms-settings:developers
  ```

### Pasos para correrlo en otro PC
1. Clonar el repositorio:
   ```powershell
   git clone <url-del-repositorio>
   ```
2. Entrar a la carpeta del proyecto:
   ```powershell
   cd taller_1
   ```
3. Obtener los 2 archivos de configuración de Firebase:
   - **Opción rápida:** copiar los archivos `lib/firebase_options.dart` y `android/app/google-services.json` compartidos en privado en sus rutas respectivas.
   - **Opción con Firebase CLI:** si tienes rol de editor en el proyecto de Firebase, ejecuta `firebase login` y `flutterfire configure` seleccionando `android` y `web`.
4. Instalar dependencias:
   ```powershell
   flutter pub get
   ```
5. Ejecutar la aplicación:
   - En Web (Edge):
     ```powershell
     flutter run -d edge
     ```
   - En Android (emulador o celular conectado):
     ```powershell
     flutter run
     ```

## Flujo de prueba sugerido

1. Abrir `/catalogo` sin sesión y verificar que redirige a la pantalla de bienvenida.
2. Crear una cuenta o iniciar sesión.
3. Si es la primera vez con la base vacía, habilitar temporalmente escritura en `peliculas` en Firestore Rules, pulsar **Cargar catálogo inicial** y volver a cerrar `allow write: if false;`.
4. Probar el buscador, navegar a una categoría con *Ver todo* (flecha de regreso) y marcar favoritos en **Mi lista**.
5. Abrir una película, verificar la portada antes de pulsar *Play*, probar controles (`±10s`, barra, volumen, velocidad) y el botón **Ver tráiler oficial en YouTube**.
6. Volver al catálogo para confirmar que aparece en **Continuar viendo** con progreso guardado y reanudar donde quedó.
7. Revisar **Mi perfil** y probar **Cerrar sesión**.
