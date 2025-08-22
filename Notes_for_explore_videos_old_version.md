# Documentación del Flujo de Videos en UWIFI App

## 1. Flujo de Exploración y Reproducción de Videos

### 1.1 Arquitectura General

La funcionalidad de videos en la aplicación UWIFI se divide en dos componentes principales:

1. **Video Explorer (Explorador de Videos)**: Permite al usuario buscar, filtrar y seleccionar videos por categorías.
2. **TikTok-style Video Feed (Feed de Videos estilo TikTok)**: Reproduce los videos seleccionados en un formato de scroll vertical similar a TikTok/Instagram.

### 1.2 Flujo de Datos

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│                 │     │                 │     │                 │
│  API/Backend    │────▶│  Repositories   │────▶│   Use Cases     │
│                 │     │                 │     │                 │
└─────────────────┘     └─────────────────┘     └────────┬────────┘
                                                         │
                                                         ▼
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│                 │     │                 │     │                 │
│  UI Components  │◀────│  State (BLoC)   │◀────│   Events        │
│                 │     │                 │     │                 │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

## 2. Explorador de Videos (VideoExplorerPage)

### 2.1 Inicialización y Carga de Datos

1. En `initState()` de `VideoExplorerPage`:
   - Se inicializan controladores de animación para efectos visuales
   - Se configura el scroll infinito para cargar más videos
   - Se cargan las categorías disponibles mediante `LoadCategoriesEvent`
   - Se cargan automáticamente todos los videos con `FilterByCategory(categoryName: 'Todos')`

2. Flujo de carga de categorías:
   ```
   initState() → LoadCategoriesEvent → VideoExplorerBloc._onLoadCategories → getGenresWithVideosUseCase → API
   ```

3. Flujo de carga de videos:
   ```
   FilterByCategory → VideoExplorerBloc._onFilterByCategory → getAdsUseCase/getAdsWithParamsUseCase → API
   ```

### 2.2 Filtrado y Búsqueda

1. **Filtrado por Categoría**:
   - El usuario selecciona una categoría en la UI
   - Se dispara `FilterByCategory` con el ID y nombre de la categoría
   - El bloc filtra los videos y actualiza el estado
   - La UI se reconstruye mostrando solo los videos de esa categoría

2. **Búsqueda por Texto**:
   - El usuario ingresa texto en la barra de búsqueda
   - Se dispara `SearchVideosEvent` con el query
   - El bloc filtra los videos por título/descripción y actualiza el estado
   - La UI muestra los resultados filtrados

### 2.3 Selección de Video

Cuando el usuario selecciona un video en el explorador:

1. Se llama a `_onVideoTap(video, index)`
2. Se dispara `SelectVideoEvent` con el ID del video y el índice de inicio
3. El bloc procesa el evento en `_onSelectVideo` y emite `VideoSelectedForPlayback`
4. El listener en `build()` detecta este estado y:
   - Cierra el explorador con animación
   - Llama a `widget.onVideoSelected` con el video seleccionado, la playlist y el índice

## 3. Reproductor de Videos Estilo TikTok (TikTokVideoFeedPage)

### 3.1 Inicialización y Carga

1. En `initState()` de `TikTokVideoFeedPage`:
   - Se inicializa `PageController` para el scroll vertical
   - Se inicializa `TikTokVideoManager` para gestionar videos
   - Se carga la lista inicial de videos con `LoadVideosPaginatedEvent`

2. Estructura de la página:
   - Un `PageView` vertical que contiene los videos
   - Cada página es un `TikTokVideoPlayer` con controles superpuestos
   - Indicadores de progreso y botones de acción (like, info, etc.)

### 3.2 Reproducción y Navegación

1. **Reproducción Automática**:
   - Solo se reproduce el video actual (visible en pantalla)
   - Al hacer scroll, el video anterior se pausa y el nuevo se reproduce
   - El `TikTokVideoManager` coordina qué video debe reproducirse

2. **Navegación entre Videos**:
   - El usuario navega con scroll vertical entre videos
   - Al cambiar de video, se actualiza `_currentIndex`
   - El `PageController` se sincroniza con el índice actual

3. **Finalización de Video**:
   - Cuando un video termina, se detecta en `_onVideoProgress`
   - Se llama a `_handleVideoFinished` que notifica a la página principal
   - La página principal decide si avanzar automáticamente o esperar input del usuario

### 3.3 Navegación por Categorías

1. El usuario puede cambiar entre categorías con gestos horizontales
2. Al cambiar de categoría:
   - Se actualiza el indicador visual en la parte superior
   - Se cargan los videos de la nueva categoría
   - Se reinicia la reproducción con el primer video de la categoría

## 4. Conexión entre Explorador y Reproductor

### 4.1 Flujo de Selección y Reproducción

1. El usuario abre el explorador desde la página principal
2. Navega/filtra por categorías o búsqueda
3. Selecciona un video específico
4. El explorador se cierra y pasa al reproductor:
   - El video seleccionado
   - La lista completa de videos filtrados (como playlist)
   - El índice de inicio para reproducción

5. El reproductor inicializa la lista y comienza la reproducción desde el índice indicado

### 4.2 Identificación de Categoría y Video

1. **Identificación de Categoría**:
   - Se almacena en `VideoExplorerState.selectedCategory`
   - Se usa para filtrar videos y mostrar el indicador visual de categoría seleccionada

2. **Identificación de Video**:
   - Cada video tiene un ID único (`video.id`)
   - Se usa `SelectVideoEvent(videoId: video.id, startIndex: index)` para identificar el video seleccionado
   - El índice se usa para posicionar el PageView en el video correcto

## 5. Recomendaciones para Subir Videos

Para asegurar una visualización óptima en la aplicación:

1. **Resolución recomendada**:
   - Videos verticales: 1080x1920 (9:16)
   - Videos horizontales: 1920x1080 (16:9)

2. **Formato y compresión**:
   - Formato: MP4 con codificación H.264
   - Bitrate: 2-5 Mbps para balance entre calidad y tamaño
   - Framerate: 30fps

3. **Consideraciones adicionales**:
   - Duración recomendada: 15-60 segundos para mejor experiencia
   - Tamaño máximo: 50MB para asegurar carga rápida
   - Audio: AAC a 128-192 Kbps