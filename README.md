#  Pokémon App con Flutter

Aplicación móvil desarrollada en Flutter que consume la API de PokéAPI para mostrar información detallada de Pokémon, con una funcionalidad adicional de HTTP Status Dogs.

##  Características Principales

###  Lista de Pokémon
- Visualización de 150 Pokémon con sus imágenes
- Barra de búsqueda en tiempo real
- Diseño con cards interactivas
- Navegación fluida entre pantallas

###  Detalles de Pokémon
Al seleccionar un Pokémon se muestra:
- Imagen oficial en alta calidad
- Información básica (ID, nombre, altura, peso)
- Tipos de Pokémon
- Habilidades (normales y ocultas)
- Estadísticas con barras de progreso
- Lista de movimientos

###  HTTP Status Dogs (Bonus)
- Visualización de códigos HTTP con imágenes de perritos
- 18 códigos HTTP diferentes (200, 404, 418, 500, etc.)
- Selección aleatoria o específica por código
- Interfaz educativa y divertida

##  Tecnologías Utilizadas

- **Flutter** - Framework de desarrollo
- **Dart** - Lenguaje de programación
- **http** - Paquete para peticiones HTTP
- **PokéAPI** - API de datos de Pokémon
- **HTTP.dog API** - API de imágenes de códigos HTTP

##  APIs Consumidas

1. **PokéAPI**: `https://pokeapi.co/api/v2/pokemon`
   - Obtención de lista de Pokémon
   - Detalles completos de cada Pokémon

2. **HTTP.dog**: `https://http.dog/[código].jpg`
   - Imágenes de perritos representando códigos HTTP

##  Proceso de Desarrollo

1. **Configuración inicial**: Creación de la estructura básica de la app
2. **Integración PokéAPI**: Consumo de datos y visualización de lista
3. **Funcionalidad de búsqueda**: Implementación de filtrado en tiempo real
4. **Pantalla de detalles**: Desarrollo de vista completa de información
5. **Manejo de datos JSON**: Procesamiento seguro con validaciones
6. **Feature adicional**: Integración de HTTP Status Dogs
7. **Optimización**: Manejo de errores y experiencia de usuario

##  Características de UI/UX

- Diseño Material Design
- Gradientes de color atractivos
- Animaciones y transiciones suaves
- Indicadores de carga
- Manejo de errores visuales
- Responsive design

##  Dependencias

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
```

##  Desafíos Resueltos

- **Manejo de tipos dinámicos**: Casting seguro de datos JSON
- **CORS en Flutter Web**: Cambio de APIs para compatibilidad
- **Null safety**: Implementación de verificaciones exhaustivas
- **Rendimiento**: Optimización de carga de imágenes

##  Aprendizajes Clave

- Consumo de APIs RESTful en Flutter
- Navegación entre pantallas
- Gestión de estado con StatefulWidget
- Procesamiento de datos JSON complejos
- Diseño de interfaces atractivas
- Resolución de problemas de CORS

---

Desarrollado con usando Flutter