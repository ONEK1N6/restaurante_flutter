import 'package:equatable/equatable.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/plato.dart';

class PedidoResponseModel extends Equatable {
  final int id;
  final int numeroMesa;
  final ClienteModel cliente;
  final PlatoModel plato;
  final DateTime fechaPedido;

  const PedidoResponseModel({
    required this.id,
    required this.numeroMesa,
    required this.cliente,
    required this.plato,
    required this.fechaPedido,
  });

  factory PedidoResponseModel.fromJson(Map<String, dynamic> json) {
    return PedidoResponseModel(
      id: json['id'],
      numeroMesa: json['numeroMesa'],
      cliente: ClienteModel.fromJson(json['cliente']),
      plato: PlatoModel.fromJson(json['plato']),
      fechaPedido: DateTime.parse(json['fechaPedido']),
    );
  }

  Pedido toEntity() {
    return Pedido(
      id: id,
      numeroMesa: numeroMesa,
      cliente: cliente.toEntity(),
      plato: plato.toEntity(),
      fechaPedido: fechaPedido,
    );
  }

  @override
  List<Object> get props => [id, numeroMesa, cliente, plato, fechaPedido];
}

class PedidoRequestModel extends Equatable {
  final int numeroMesa;
  final int clienteId;
  final int platoId;

  const PedidoRequestModel({
    required this.numeroMesa,
    required this.clienteId,
    required this.platoId,
  });

  Map<String, dynamic> toJson() {
    return {
      'numeroMesa': numeroMesa,
      'clienteId': clienteId,
      'platoId': platoId,
    };
  }

  @override
  List<Object> get props => [numeroMesa, clienteId, platoId];
}

class ClienteModel extends Equatable {
  final int id;
  final String nombre;
  final String telefono;

  const ClienteModel({
    required this.id,
    required this.nombre,
    required this.telefono,
  });

  factory ClienteModel.fromJson(Map<String, dynamic> json) {
    return ClienteModel(
      id: json['id'],
      nombre: json['nombre'],
      telefono: json['telefono'] ?? '',
    );
  }

  Cliente toEntity() {
    return Cliente(id: id, nombre: nombre, telefono: telefono);
  }

  @override
  List<Object> get props => [id, nombre, telefono];
}

class PlatoModel extends Equatable {
  final int id;
  final String nombre;
  final String descripcion;
  final double precio;

  const PlatoModel({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
  });

  factory PlatoModel.fromJson(Map<String, dynamic> json) {
    return PlatoModel(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'] ?? '',
      precio: json['precio'].toDouble(),
    );
  }

  Plato toEntity() {
    return Plato(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      precio: precio,
    );
  }

  @override
  List<Object> get props => [id, nombre, descripcion, precio];
}
