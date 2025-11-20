import 'package:equatable/equatable.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/plato.dart';

class PedidoRequestDTO extends Equatable {
  final int numeroMesa;
  final Cliente cliente;
  final Plato plato;

  const PedidoRequestDTO({
    required this.numeroMesa,
    required this.cliente,
    required this.plato,
  });

  @override
  List<Object> get props => [numeroMesa, cliente, plato];
}

class PedidoResponseDTO extends Equatable {
  final int id;
  final int numeroMesa;
  final Cliente cliente;
  final Plato plato;
  final DateTime fechaPedido;

  const PedidoResponseDTO({
    required this.id,
    required this.numeroMesa,
    required this.cliente,
    required this.plato,
    required this.fechaPedido,
  });

  factory PedidoResponseDTO.fromJson(Map<String, dynamic> json) {
    return PedidoResponseDTO(
      id: json['id'],
      numeroMesa: json['numeroMesa'],
      cliente: Cliente(
        id: json['cliente']['id'],
        nombre: json['cliente']['nombre'],
        telefono: json['cliente']['telefono'] ?? '',
      ),
      plato: Plato(
        id: json['plato']['id'],
        nombre: json['plato']['nombre'],
        descripcion: json['plato']['descripcion'] ?? '',
        precio: json['plato']['precio'].toDouble(),
      ),
      fechaPedido: DateTime.parse(json['fechaPedido']),
    );
  }

  @override
  List<Object> get props => [id, numeroMesa, cliente, plato, fechaPedido];
}
