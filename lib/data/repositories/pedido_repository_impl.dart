import 'package:dartz/dartz.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../../core/errors/failures.dart';
import '../datasources/pedido_remote_data_source.dart';
import '../models/pedido_request_dto.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  final PedidoRemoteDataSource remoteDataSource;

  PedidoRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Pedido>>> getPedidos() async {
    try {
      final pedidos = await remoteDataSource.getPedidos();
      return Right(pedidos.map((model) => model.toEntity()).toList());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure('Error inesperado: $e'));
    }
  }

  @override
  Future<Either<Failure, Pedido>> getPedido(int id) async {
    try {
      final pedido = await remoteDataSource.getPedido(id);
      return Right(pedido.toEntity());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure('Error inesperado: $e'));
    }
  }

  @override
  Future<Either<Failure, Pedido>> createPedido(Pedido pedido) async {
    try {
      final pedidoRequest = PedidoRequestDTO(
        numeroMesa: pedido.numeroMesa,
        cliente: pedido.cliente,
        plato: pedido.plato,
      );
      final createdPedido = await remoteDataSource.createPedido(pedidoRequest);
      return Right(
        Pedido(
          id: createdPedido.id,
          numeroMesa: createdPedido.numeroMesa,
          cliente: createdPedido.cliente,
          plato: createdPedido.plato,
          fechaPedido: createdPedido.fechaPedido,
        ),
      );
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure('Error inesperado: $e'));
    }
  }

  @override
  Future<Either<Failure, Pedido>> updatePedido(int id, Pedido pedido) async {
    try {
      final pedidoRequest = PedidoRequestDTO(
        numeroMesa: pedido.numeroMesa,
        cliente: pedido.cliente,
        plato: pedido.plato,
      );
      final updatedPedido = await remoteDataSource.updatePedido(
        id,
        pedidoRequest,
      );
      return Right(
        Pedido(
          id: updatedPedido.id,
          numeroMesa: updatedPedido.numeroMesa,
          cliente: updatedPedido.cliente,
          plato: updatedPedido.plato,
          fechaPedido: updatedPedido.fechaPedido,
        ),
      );
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure('Error inesperado: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePedido(int id) async {
    try {
      await remoteDataSource.deletePedido(id);
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(ServerFailure('Error inesperado: $e'));
    }
  }
}
