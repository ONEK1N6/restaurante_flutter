import 'cliente.dart';
import 'plato.dart';

class Pedido {
  final int id;
  final int numeroMesa;
  final Cliente cliente;
  final Plato plato;
  final DateTime fechaPedido;

  Pedido({
    required this.id,
    required this.numeroMesa,
    required this.cliente,
    required this.plato,
    required this.fechaPedido,
  });
}
