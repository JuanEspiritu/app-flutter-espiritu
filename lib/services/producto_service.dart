import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/producto.dart';

class ProductoService {
  // URL base para el emulador de Android
  static const String _baseUrlAndroid = 'http://10.0.2.2:8080/api/productos';
  // URL base para iOS Simulator y web
  static const String _baseUrlDefault = 'http://localhost:8080/api/productos';
  
  // Detectar automáticamente la plataforma y usar la URL correcta
  static String get baseUrl {
    try {
      if (Platform.isAndroid) {
        return _baseUrlAndroid;
      }
    } catch (e) {
      // Si Platform.isAndroid falla (por ejemplo, en web), usar default
    }
    return _baseUrlDefault;
  }

  // Headers comunes para todas las peticiones
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  // Timeout para las peticiones
  static const Duration _timeout = Duration(seconds: 10);

  /// Obtener todos los productos
  static Future<ApiResponse<List<Producto>>> obtenerTodos() async {
    try {
      final response = await http
          .get(
            Uri.parse(baseUrl),
            headers: _headers,
          )
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        if (data is List) {
          return data.map((json) => Producto.fromJson(json)).toList();
        }
        throw Exception('Formato de datos inválido');
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Obtener producto por ID
  static Future<ApiResponse<Producto>> obtenerPorId(int id) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/$id'),
            headers: _headers,
          )
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        if (data is Map<String, dynamic>) {
          return Producto.fromJson(data);
        }
        throw Exception('Formato de datos inválido');
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Crear nuevo producto
  static Future<ApiResponse<Producto>> crear(Producto producto) async {
    try {
      final body = json.encode(producto.toJson());
      
      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: _headers,
            body: body,
          )
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        if (data is Map<String, dynamic>) {
          return Producto.fromJson(data);
        }
        throw Exception('Formato de datos inválido');
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Actualizar producto existente
  static Future<ApiResponse<Producto>> actualizar(int id, Producto producto) async {
    try {
      final body = json.encode(producto.toJson());
      
      final response = await http
          .put(
            Uri.parse('$baseUrl/$id'),
            headers: _headers,
            body: body,
          )
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        if (data is Map<String, dynamic>) {
          return Producto.fromJson(data);
        }
        throw Exception('Formato de datos inválido');
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Eliminar producto
  static Future<ApiResponse<String>> eliminar(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/$id'),
            headers: _headers,
          )
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        return 'Producto eliminado exitosamente';
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Buscar productos por nombre
  static Future<ApiResponse<List<Producto>>> buscarPorNombre(String nombre) async {
    try {
      final uri = Uri.parse('$baseUrl/buscar').replace(
        queryParameters: {'nombre': nombre},
      );

      final response = await http
          .get(uri, headers: _headers)
          .timeout(_timeout);

      return _handleResponse(response, (data) {
        if (data is List) {
          return data.map((json) => Producto.fromJson(json)).toList();
        }
        throw Exception('Formato de datos inválido');
      });
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Manejar la respuesta HTTP y convertirla a ApiResponse
  static ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic) dataConverter,
  ) {
    try {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>(
          success: jsonResponse['success'] ?? true,
          message: jsonResponse['message'] ?? 'Operación exitosa',
          data: jsonResponse['data'] != null 
              ? dataConverter(jsonResponse['data'])
              : null,
          total: jsonResponse['total'],
        );
      } else {
        return ApiResponse<T>(
          success: false,
          message: jsonResponse['message'] ?? 'Error en el servidor',
          data: null,
        );
      }
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Error al procesar la respuesta: ${e.toString()}',
        data: null,
      );
    }
  }

  /// Manejar errores de conexión y otros errores
  static ApiResponse<T> _handleError<T>(dynamic error) {
    String message = 'Error desconocido';
    
    if (error is SocketException) {
      message = 'Error de conexión. Verifique su conexión a internet y que el servidor esté funcionando.';
    } else if (error is HttpException) {
      message = 'Error HTTP: ${error.message}';
    } else if (error is FormatException) {
      message = 'Error de formato en los datos recibidos';
    } else if (error.toString().contains('TimeoutException')) {
      message = 'Tiempo de espera agotado. El servidor no responde.';
    } else {
      message = error.toString();
    }

    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
    );
  }

  /// Verificar conectividad con el servidor
  static Future<bool> verificarConectividad() async {
    try {
      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}