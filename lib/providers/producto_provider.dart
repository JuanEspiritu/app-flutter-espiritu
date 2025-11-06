import 'package:flutter/foundation.dart';
import '../models/producto.dart';
import '../services/producto_service.dart';

enum EstadoCarga { inicial, cargando, exitoso, error }

class ProductoProvider with ChangeNotifier {
  // Lista de productos
  List<Producto> _productos = [];
  List<Producto> get productos => _productos;

  // Producto seleccionado para ver detalles
  Producto? _productoSeleccionado;
  Producto? get productoSeleccionado => _productoSeleccionado;

  // Estados de carga
  EstadoCarga _estadoCarga = EstadoCarga.inicial;
  EstadoCarga get estadoCarga => _estadoCarga;

  EstadoCarga _estadoCargaDetalle = EstadoCarga.inicial;
  EstadoCarga get estadoCargaDetalle => _estadoCargaDetalle;

  // Mensajes de error
  String _mensajeError = '';
  String get mensajeError => _mensajeError;

  // Búsqueda
  String _terminoBusqueda = '';
  String get terminoBusqueda => _terminoBusqueda;

  List<Producto> _productosFiltrados = [];
  List<Producto> get productosFiltrados => _productosFiltrados;

  // Total de productos (para paginación futura)
  int _total = 0;
  int get total => _total;

  /// Cargar todos los productos
  Future<void> cargarProductos() async {
    _estadoCarga = EstadoCarga.cargando;
    _mensajeError = '';
    notifyListeners();

    try {
      final response = await ProductoService.obtenerTodos();
      
      if (response.success && response.data != null) {
        _productos = response.data!;
        _total = response.total ?? _productos.length;
        _estadoCarga = EstadoCarga.exitoso;
        _filtrarProductos(); // Aplicar filtro actual si existe
      } else {
        _mensajeError = response.message;
        _estadoCarga = EstadoCarga.error;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      _estadoCarga = EstadoCarga.error;
    }
    
    notifyListeners();
  }

  /// Cargar producto por ID
  Future<void> cargarProductoPorId(int id) async {
    _estadoCargaDetalle = EstadoCarga.cargando;
    _mensajeError = '';
    notifyListeners();

    try {
      final response = await ProductoService.obtenerPorId(id);
      
      if (response.success && response.data != null) {
        _productoSeleccionado = response.data;
        _estadoCargaDetalle = EstadoCarga.exitoso;
      } else {
        _mensajeError = response.message;
        _estadoCargaDetalle = EstadoCarga.error;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      _estadoCargaDetalle = EstadoCarga.error;
    }
    
    notifyListeners();
  }

  /// Crear nuevo producto
  Future<bool> crearProducto(Producto producto) async {
    try {
      final response = await ProductoService.crear(producto);
      
      if (response.success && response.data != null) {
        _productos.add(response.data!);
        _filtrarProductos();
        notifyListeners();
        return true;
      } else {
        _mensajeError = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Actualizar producto existente
  Future<bool> actualizarProducto(int id, Producto producto) async {
    try {
      final response = await ProductoService.actualizar(id, producto);
      
      if (response.success && response.data != null) {
        final index = _productos.indexWhere((p) => p.id == id);
        if (index != -1) {
          _productos[index] = response.data!;
          _filtrarProductos();
        }
        
        // Actualizar producto seleccionado si es el mismo
        if (_productoSeleccionado?.id == id) {
          _productoSeleccionado = response.data;
        }
        
        notifyListeners();
        return true;
      } else {
        _mensajeError = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Eliminar producto
  Future<bool> eliminarProducto(int id) async {
    try {
      final response = await ProductoService.eliminar(id);
      
      if (response.success) {
        _productos.removeWhere((p) => p.id == id);
        _filtrarProductos();
        
        // Limpiar producto seleccionado si es el que se eliminó
        if (_productoSeleccionado?.id == id) {
          _productoSeleccionado = null;
        }
        
        notifyListeners();
        return true;
      } else {
        _mensajeError = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Buscar productos por nombre
  Future<void> buscarProductos(String termino) async {
    _terminoBusqueda = termino.trim();
    
    if (_terminoBusqueda.isEmpty) {
      // Si no hay término de búsqueda, mostrar todos los productos
      _filtrarProductos();
      return;
    }

    _estadoCarga = EstadoCarga.cargando;
    _mensajeError = '';
    notifyListeners();

    try {
      final response = await ProductoService.buscarPorNombre(_terminoBusqueda);
      
      if (response.success && response.data != null) {
        _productos = response.data!;
        _total = response.total ?? _productos.length;
        _estadoCarga = EstadoCarga.exitoso;
        _filtrarProductos();
      } else {
        _mensajeError = response.message;
        _estadoCarga = EstadoCarga.error;
      }
    } catch (e) {
      _mensajeError = 'Error inesperado: ${e.toString()}';
      _estadoCarga = EstadoCarga.error;
    }
    
    notifyListeners();
  }

  /// Filtrar productos localmente (para búsqueda en tiempo real)
  void filtrarProductosLocal(String termino) {
    _terminoBusqueda = termino.trim().toLowerCase();
    _filtrarProductos();
    notifyListeners();
  }

  /// Aplicar filtros locales a la lista de productos
  void _filtrarProductos() {
    if (_terminoBusqueda.isEmpty) {
      _productosFiltrados = List.from(_productos);
    } else {
      _productosFiltrados = _productos.where((producto) {
        return producto.nombre.toLowerCase().contains(_terminoBusqueda) ||
               producto.descripcion.toLowerCase().contains(_terminoBusqueda);
      }).toList();
    }
  }

  /// Limpiar búsqueda
  void limpiarBusqueda() {
    _terminoBusqueda = '';
    _filtrarProductos();
    notifyListeners();
  }

  /// Seleccionar producto para ver detalles
  void seleccionarProducto(Producto producto) {
    _productoSeleccionado = producto;
    _estadoCargaDetalle = EstadoCarga.exitoso;
    notifyListeners();
  }

  /// Limpiar producto seleccionado
  void limpiarProductoSeleccionado() {
    _productoSeleccionado = null;
    _estadoCargaDetalle = EstadoCarga.inicial;
    notifyListeners();
  }

  /// Limpiar mensaje de error
  void limpiarError() {
    _mensajeError = '';
    notifyListeners();
  }

  /// Refrescar datos (útil para pull-to-refresh)
  Future<void> refrescar() async {
    await cargarProductos();
  }

  /// Verificar conectividad con el servidor
  Future<bool> verificarConectividad() async {
    return await ProductoService.verificarConectividad();
  }

  /// Obtener producto por ID de la lista local
  Producto? obtenerProductoLocal(int id) {
    try {
      return _productos.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Verificar si hay productos cargados
  bool get hayProductos => _productos.isNotEmpty;

  /// Verificar si está cargando
  bool get estaCargando => _estadoCarga == EstadoCarga.cargando;

  /// Verificar si hay error
  bool get hayError => _estadoCarga == EstadoCarga.error;

  /// Verificar si los datos están listos
  bool get datosListos => _estadoCarga == EstadoCarga.exitoso;

  /// Contar productos en stock
  int get productosEnStock => _productos.where((p) => p.stock > 0).length;

  /// Calcular valor total del inventario
  double get valorTotalInventario => _productos.fold(
    0.0, 
    (total, producto) => total + (producto.precio * producto.stock)
  );
}