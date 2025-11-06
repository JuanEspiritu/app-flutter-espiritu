# 📱 Aplicación Flutter - Gestión de Productos

Una aplicación Flutter completa que se conecta a una API REST de Spring Boot para gestionar productos.

## 🚀 Características

- **CRUD completo** de productos (Crear, Leer, Actualizar, Eliminar)
- **Búsqueda en tiempo real** por nombre y descripción
- **Pull to refresh** para actualizar la lista
- **Interfaz moderna** con Material Design 3
- **Manejo de estados** con Provider
- **Validaciones** en formularios
- **Estados de carga** y manejo de errores
- **Compatibilidad** con Android e iOS

## 🏗️ Arquitectura

```
lib/
├── models/
│   └── producto.dart          # Modelo de datos y ApiResponse
├── services/
│   └── producto_service.dart  # Servicio HTTP para API calls
├── providers/
│   └── producto_provider.dart # Manejo de estado con Provider
├── screens/
│   ├── productos_screen.dart      # Lista de productos
│   ├── producto_detalle_screen.dart # Detalles del producto
│   └── producto_form_screen.dart    # Formulario crear/editar
└── main.dart                  # Configuración de la app
```

## 🔧 Configuración del Backend

Asegúrate de que tu API de Spring Boot esté ejecutándose en:
- **Desarrollo local**: `http://localhost:8080/api/productos`
- **Android Emulator**: `http://10.0.2.2:8080/api/productos` (configurado automáticamente)

### Endpoints esperados:
- `GET /api/productos` - Obtener todos los productos
- `GET /api/productos/{id}` - Obtener producto por ID
- `POST /api/productos` - Crear nuevo producto
- `PUT /api/productos/{id}` - Actualizar producto
- `DELETE /api/productos/{id}` - Eliminar producto
- `GET /api/productos/buscar?nombre={nombre}` - Buscar por nombre

### Formato de respuesta JSON esperado:
```json
{
  "success": true,
  "message": "Productos obtenidos exitosamente",
  "data": [
    {
      "id": 1,
      "nombre": "Laptop Dell XPS 13",
      "descripcion": "Laptop ultradelgada con procesador Intel i7",
      "precio": 2499.99,
      "stock": 15,
      "fechaCreacion": "2025-11-06T14:23:55.938798",
      "fechaActualizacion": "2025-11-06T14:23:55.938809"
    }
  ],
  "total": 5
}
```

## 📦 Instalación y Ejecución

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Verificar configuración
```bash
flutter doctor
```

### 3. Ejecutar la aplicación
```bash
# Para Android
flutter run

# Para iOS
flutter run

# Para web (requiere CORS configurado en el backend)
flutter run -d web
```

## 🔧 Configuración de Permisos

### Android
Los permisos ya están configurados en `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### iOS
Las configuraciones ya están en `ios/Runner/Info.plist` para permitir conexiones HTTP.

## 🛠️ Dependencias

- **flutter**: SDK de Flutter
- **provider**: Manejo de estado
- **http**: Cliente HTTP para API calls
- **cupertino_icons**: Iconos de iOS

## 📱 Funcionalidades de la App

### Pantalla Principal (Lista de Productos)
- Lista de productos con información resumida
- Búsqueda en tiempo real
- Pull to refresh
- Estadísticas del inventario
- Menú contextual para cada producto

### Pantalla de Detalles
- Información completa del producto
- Diseño atractivo con tarjetas
- Opciones para editar y eliminar

### Formulario de Producto
- Validaciones completas
- Campos obligatorios marcados
- Feedback visual para errores
- Modo crear/editar automático

## 🔄 Estados de la Aplicación

- **Inicial**: Estado por defecto
- **Cargando**: Mostrando indicador de carga
- **Exitoso**: Datos cargados correctamente
- **Error**: Manejo de errores con mensajes descriptivos

## 🚨 Solución de Problemas

### Error de conexión
1. Verifica que el backend esté ejecutándose
2. Comprueba la URL en `lib/services/producto_service.dart`
3. Para Android emulator, asegúrate de usar `http://10.0.2.2:8080`

### Errores de compilación
```bash
flutter clean
flutter pub get
flutter run
```

### Problemas de red en Android
Verifica que `android:usesCleartextTraffic="true"` esté en AndroidManifest.xml

## 🎨 Personalización

### Cambiar colores del tema
Edita `lib/main.dart` en la sección `ThemeData`:
```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.blue, // Cambia este color
),
```

### Modificar URL del backend
Edita `lib/services/producto_service.dart`:
```dart
static const String _baseUrlDefault = 'http://tu-servidor:puerto/api/productos';
```

## 📄 Licencia

Este proyecto fue creado como ejemplo educativo.

---

¡Tu aplicación Flutter está lista! 🎉

Para cualquier problema, revisa los logs de Flutter con:
```bash
flutter logs
```
