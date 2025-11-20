import 'package:flutter/material.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/usecases/pedido_usecases.dart';
import '../../core/errors/failures.dart';

class PedidoProvider with ChangeNotifier {
  final GetPedidos getPedidos;
  final GetPedidoById getPedidoById;
  final CreatePedido createPedido;
  final UpdatePedido updatePedido;
  final DeletePedido deletePedido;

  PedidoProvider({
    required this.getPedidos,
    required this.getPedidoById,
    required this.createPedido,
    required this.updatePedido,
    required this.deletePedido,
  });

  List<Pedido> _pedidos = [];
  List<Pedido> get pedidos => _pedidos;

  Pedido? _selectedPedido;
  Pedido? get selectedPedido => _selectedPedido;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadPedidos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await getPedidos();

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _pedidos = [];
      },
      (pedidos) {
        _pedidos = pedidos;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPedido(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await getPedidoById(id);

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _selectedPedido = null;
      },
      (pedido) {
        _selectedPedido = pedido;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addPedido(Pedido pedido) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await createPedido(pedido);

    var success = false;
    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
      },
      (newPedido) {
        _pedidos.add(newPedido);
        success = true;
      },
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> editPedido(int id, Pedido pedido) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await updatePedido(id, pedido);

    var success = false;
    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
      },
      (updatedPedido) {
        final index = _pedidos.indexWhere((p) => p.id == id);
        if (index != -1) {
          _pedidos[index] = updatedPedido;
        }
        _selectedPedido = updatedPedido;
        success = true;
      },
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> removePedido(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await deletePedido(id);

    var success = false;
    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
      },
      (_) {
        _pedidos.removeWhere((p) => p.id == id);
        if (_selectedPedido?.id == id) {
          _selectedPedido = null;
        }
        success = true;
      },
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPedido = null;
    notifyListeners();
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is NetworkFailure) {
      return 'Error de conexión: ${failure.message}';
    } else {
      return 'Error inesperado: ${failure.message}';
    }
  }
}
