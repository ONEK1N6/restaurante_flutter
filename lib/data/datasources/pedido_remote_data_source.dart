import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/pedido_model.dart';
import '../models/pedido_request_dto.dart'; // ✅ Agregar esta importación

abstract class PedidoRemoteDataSource {
  Future<List<PedidoResponseModel>> getPedidos();
  Future<PedidoResponseModel> getPedido(int id);
  Future<PedidoResponseDTO> createPedido(
    PedidoRequestDTO pedido,
  ); // ✅ Cambiar el tipo de retorno
  Future<PedidoResponseDTO> updatePedido(
    int id,
    PedidoRequestDTO pedido,
  ); // ✅ Cambiar el tipo de retorno
  Future<void> deletePedido(int id);
}

class PedidoRemoteDataSourceImpl implements PedidoRemoteDataSource {
  final http.Client client;

  PedidoRemoteDataSourceImpl({required this.client});

  @override
  Future<List<PedidoResponseModel>> getPedidos() async {
    try {
      final response = await client
          .get(Uri.parse('${AppConstants.baseUrl}/pedidos'))
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList
            .map((json) => PedidoResponseModel.fromJson(json))
            .toList();
      } else {
        throw ServerFailure('Error al obtener pedidos: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure('Error de conexión: $e');
    }
  }

  @override
  Future<PedidoResponseModel> getPedido(int id) async {
    try {
      final response = await client
          .get(Uri.parse('${AppConstants.baseUrl}/pedidos/$id'))
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        return PedidoResponseModel.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw ServerFailure('Pedido no encontrado');
      } else {
        throw ServerFailure('Error al obtener pedido: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure('Error de conexión: $e');
    }
  }

  @override
  Future<PedidoResponseDTO> createPedido(PedidoRequestDTO pedido) async {
    try {
      // PRIMERO: Crear el cliente en el backend
      final clienteResponse = await client.post(
        Uri.parse('${AppConstants.baseUrl}/clientes'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nombre': pedido.cliente.nombre,
          'telefono': pedido.cliente.telefono,
        }),
      );

      if (clienteResponse.statusCode != 201) {
        throw ServerFailure(
          'Error al crear cliente: ${clienteResponse.statusCode}',
        );
      }

      final clienteData = json.decode(clienteResponse.body);
      final clienteId = clienteData['id'];

      // SEGUNDO: Crear el plato en el backend
      final platoResponse = await client.post(
        Uri.parse('${AppConstants.baseUrl}/platos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nombre': pedido.plato.nombre,
          'descripcion': pedido.plato.descripcion,
          'precio': pedido.plato.precio,
        }),
      );

      if (platoResponse.statusCode != 201) {
        throw ServerFailure(
          'Error al crear plato: ${platoResponse.statusCode}',
        );
      }

      final platoData = json.decode(platoResponse.body);
      final platoId = platoData['id'];

      // TERCERO: Crear el pedido con los IDs reales del backend
      final pedidoResponse = await client.post(
        Uri.parse('${AppConstants.baseUrl}/pedidos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'numeroMesa': pedido.numeroMesa,
          'clienteId': clienteId,
          'platoId': platoId,
        }),
      );

      if (pedidoResponse.statusCode == 201) {
        return PedidoResponseDTO.fromJson(json.decode(pedidoResponse.body));
      } else {
        throw ServerFailure(
          'Error al crear pedido: ${pedidoResponse.statusCode}',
        );
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure('Error de conexión: $e');
    }
  }

  @override
  Future<PedidoResponseDTO> updatePedido(
    int id,
    PedidoRequestDTO pedido,
  ) async {
    try {
      // Para update, necesitamos usar los IDs existentes
      // Esto es más complejo, por ahora vamos a simplificarlo
      final response = await client
          .put(
            Uri.parse('${AppConstants.baseUrl}/pedidos/$id'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'numeroMesa': pedido.numeroMesa,
              'clienteId':
                  pedido.cliente.id, // Usar el ID existente del cliente
              'platoId': pedido.plato.id, // Usar el ID existente del plato
            }),
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        return PedidoResponseDTO.fromJson(json.decode(response.body));
      } else {
        throw ServerFailure(
          'Error al actualizar pedido: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure('Error de conexión: $e');
    }
  }

  @override
  Future<void> deletePedido(int id) async {
    try {
      final response = await client
          .delete(Uri.parse('${AppConstants.baseUrl}/pedidos/$id'))
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode != 204) {
        throw ServerFailure('Error al eliminar pedido: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure('Error de conexión: $e');
    }
  }
}
