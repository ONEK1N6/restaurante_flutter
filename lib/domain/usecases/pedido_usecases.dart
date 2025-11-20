import 'package:dartz/dartz.dart';
import '../entities/pedido.dart';
import '../repositories/pedido_repository.dart';
import '../../core/errors/failures.dart';

class GetPedidos {
  final PedidoRepository repository;

  GetPedidos(this.repository);

  Future<Either<Failure, List<Pedido>>> call() async {
    return await repository.getPedidos();
  }
}

class GetPedidoById {
  final PedidoRepository repository;

  GetPedidoById(this.repository);

  Future<Either<Failure, Pedido>> call(int id) async {
    return await repository.getPedido(id);
  }
}

class CreatePedido {
  final PedidoRepository repository;

  CreatePedido(this.repository);

  Future<Either<Failure, Pedido>> call(Pedido pedido) async {
    return await repository.createPedido(pedido);
  }
}

class UpdatePedido {
  final PedidoRepository repository;

  UpdatePedido(this.repository);

  Future<Either<Failure, Pedido>> call(int id, Pedido pedido) async {
    return await repository.updatePedido(id, pedido);
  }
}

class DeletePedido {
  final PedidoRepository repository;

  DeletePedido(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deletePedido(id);
  }
}
