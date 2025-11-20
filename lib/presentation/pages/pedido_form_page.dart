import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/plato.dart';
import '../providers/pedido_provider.dart';

class PedidoFormPage extends StatefulWidget {
  final Pedido? pedido;

  const PedidoFormPage({super.key, this.pedido});

  @override
  State<PedidoFormPage> createState() => _PedidoFormPageState();
}

class _PedidoFormPageState extends State<PedidoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _numeroMesaController = TextEditingController();
  final _clienteNombreController = TextEditingController();
  final _clienteTelefonoController = TextEditingController();
  final _platoNombreController = TextEditingController();
  final _platoDescripcionController = TextEditingController();
  final _platoPrecioController = TextEditingController();

  // Listas dinámicas para clientes y platos
  List<Cliente> _clientes = [];
  List<Plato> _platos = [];

  Cliente? _selectedCliente;
  Plato? _selectedPlato;

  bool _mostrarFormCliente = false;
  bool _mostrarFormPlato = false;
  bool _editandoCliente = false;
  bool _editandoPlato = false;

  @override
  void initState() {
    super.initState();

    if (widget.pedido != null) {
      // Si estamos editando, cargar los datos existentes
      _numeroMesaController.text = widget.pedido!.numeroMesa.toString();
      _selectedCliente = widget.pedido!.cliente;
      _selectedPlato = widget.pedido!.plato;

      // Llenar los controladores con los datos existentes para edición
      _clienteNombreController.text = widget.pedido!.cliente.nombre;
      _clienteTelefonoController.text = widget.pedido!.cliente.telefono;
      _platoNombreController.text = widget.pedido!.plato.nombre;
      _platoDescripcionController.text = widget.pedido!.plato.descripcion;
      _platoPrecioController.text = widget.pedido!.plato.precio.toStringAsFixed(
        2,
      );

      // Agregar el cliente y plato existentes a las listas
      _clientes.add(widget.pedido!.cliente);
      _platos.add(widget.pedido!.plato);
    } else {
      // Si es nuevo, mostrar los formularios para crear
      _mostrarFormCliente = true;
      _mostrarFormPlato = true;
    }
  }

  @override
  void dispose() {
    _numeroMesaController.dispose();
    _clienteNombreController.dispose();
    _clienteTelefonoController.dispose();
    _platoNombreController.dispose();
    _platoDescripcionController.dispose();
    _platoPrecioController.dispose();
    super.dispose();
  }

  void _agregarOActualizarCliente() {
    if (_clienteNombreController.text.isNotEmpty) {
      final cliente = Cliente(
        id: _editandoCliente ? _selectedCliente!.id : _clientes.length + 1,
        nombre: _clienteNombreController.text,
        telefono: _clienteTelefonoController.text,
      );

      setState(() {
        if (_editandoCliente) {
          // Actualizar cliente existente
          final index = _clientes.indexWhere(
            (c) => c.id == _selectedCliente!.id,
          );
          if (index != -1) {
            _clientes[index] = cliente;
          }
          _selectedCliente = cliente;
          _editandoCliente = false;
        } else {
          // Agregar nuevo cliente
          _clientes.add(cliente);
          _selectedCliente = cliente;
        }

        _mostrarFormCliente = false;
        _clienteNombreController.clear();
        _clienteTelefonoController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editandoCliente
                  ? 'Cliente actualizado exitosamente'
                  : 'Cliente agregado exitosamente',
            ),
          ),
        );
      }
    }
  }

  void _agregarOActualizarPlato() {
    if (_platoNombreController.text.isNotEmpty &&
        _platoPrecioController.text.isNotEmpty) {
      final plato = Plato(
        id: _editandoPlato ? _selectedPlato!.id : _platos.length + 1,
        nombre: _platoNombreController.text,
        descripcion: _platoDescripcionController.text,
        precio: double.parse(_platoPrecioController.text),
      );

      setState(() {
        if (_editandoPlato) {
          // Actualizar plato existente
          final index = _platos.indexWhere((p) => p.id == _selectedPlato!.id);
          if (index != -1) {
            _platos[index] = plato;
          }
          _selectedPlato = plato;
          _editandoPlato = false;
        } else {
          // Agregar nuevo plato
          _platos.add(plato);
          _selectedPlato = plato;
        }

        _mostrarFormPlato = false;
        _platoNombreController.clear();
        _platoDescripcionController.clear();
        _platoPrecioController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editandoPlato
                  ? 'Plato actualizado exitosamente'
                  : 'Plato agregado exitosamente',
            ),
          ),
        );
      }
    }
  }

  void _editarCliente() {
    setState(() {
      _mostrarFormCliente = true;
      _editandoCliente = true;
      _clienteNombreController.text = _selectedCliente!.nombre;
      _clienteTelefonoController.text = _selectedCliente!.telefono;
    });
  }

  void _editarPlato() {
    setState(() {
      _mostrarFormPlato = true;
      _editandoPlato = true;
      _platoNombreController.text = _selectedPlato!.nombre;
      _platoDescripcionController.text = _selectedPlato!.descripcion;
      _platoPrecioController.text = _selectedPlato!.precio.toStringAsFixed(2);
    });
  }

  void _cancelarEdicion() {
    setState(() {
      _mostrarFormCliente = false;
      _mostrarFormPlato = false;
      _editandoCliente = false;
      _editandoPlato = false;
      _clienteNombreController.clear();
      _clienteTelefonoController.clear();
      _platoNombreController.clear();
      _platoDescripcionController.clear();
      _platoPrecioController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pedido == null ? 'Nuevo Pedido' : 'Editar Pedido'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_mostrarFormCliente || _mostrarFormPlato)
            TextButton(
              onPressed: _cancelarEdicion,
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Número de Mesa
              TextFormField(
                controller: _numeroMesaController,
                decoration: const InputDecoration(
                  labelText: 'Número de Mesa *',
                  hintText: 'Ingresa el número de mesa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.table_restaurant),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el número de mesa';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Por favor ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // SECCIÓN CLIENTES
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cliente *',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          if (!_mostrarFormCliente)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_selectedCliente != null)
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    onPressed: _editarCliente,
                                  ),
                                IconButton(
                                  icon: Icon(
                                    Icons.add,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _mostrarFormCliente = true;
                                      _editandoCliente = false;
                                      _clienteNombreController.clear();
                                      _clienteTelefonoController.clear();
                                    });
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),

                      // Formulario para agregar/editar cliente
                      if (_mostrarFormCliente) ...[
                        const SizedBox(height: 16),
                        Text(
                          _editandoCliente ? 'Editar Cliente' : 'Nuevo Cliente',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _clienteNombreController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre del Cliente *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa el nombre';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _clienteTelefonoController,
                          decoration: const InputDecoration(
                            labelText: 'Teléfono',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _agregarOActualizarCliente,
                                child: Text(
                                  _editandoCliente
                                      ? 'Actualizar Cliente'
                                      : 'Agregar Cliente',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _cancelarEdicion,
                                child: const Text('Cancelar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                      ],

                      // Selector de cliente (solo mostrar si no estamos en modo edición/creación)
                      if (!_mostrarFormCliente) ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<Cliente>(
                          value: _selectedCliente,
                          decoration: const InputDecoration(
                            labelText: 'Seleccionar Cliente',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
                          ),
                          items: _clientes.map((cliente) {
                            return DropdownMenuItem<Cliente>(
                              value: cliente,
                              child: Text(
                                '${cliente.nombre} - ${cliente.telefono}',
                              ),
                            );
                          }).toList(),
                          onChanged: (cliente) {
                            setState(() {
                              _selectedCliente = cliente;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Por favor selecciona o crea un cliente';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // SECCIÓN PLATOS
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Plato *',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          if (!_mostrarFormPlato)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_selectedPlato != null)
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    onPressed: _editarPlato,
                                  ),
                                IconButton(
                                  icon: Icon(
                                    Icons.add,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _mostrarFormPlato = true;
                                      _editandoPlato = false;
                                      _platoNombreController.clear();
                                      _platoDescripcionController.clear();
                                      _platoPrecioController.clear();
                                    });
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),

                      // Formulario para agregar/editar plato
                      if (_mostrarFormPlato) ...[
                        const SizedBox(height: 16),
                        Text(
                          _editandoPlato ? 'Editar Plato' : 'Nuevo Plato',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _platoNombreController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre del Plato *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa el nombre';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _platoDescripcionController,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _platoPrecioController,
                          decoration: const InputDecoration(
                            labelText: 'Precio *',
                            border: OutlineInputBorder(),
                            prefixText: '\$ ',
                          ),
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa el precio';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Por favor ingresa un precio válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _agregarOActualizarPlato,
                                child: Text(
                                  _editandoPlato
                                      ? 'Actualizar Plato'
                                      : 'Agregar Plato',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _cancelarEdicion,
                                child: const Text('Cancelar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                      ],

                      // Selector de plato (solo mostrar si no estamos en modo edición/creación)
                      if (!_mostrarFormPlato) ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<Plato>(
                          value: _selectedPlato,
                          decoration: const InputDecoration(
                            labelText: 'Seleccionar Plato',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.restaurant),
                          ),
                          items: _platos.map((plato) {
                            return DropdownMenuItem<Plato>(
                              value: plato,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(plato.nombre),
                                  Text(
                                    '\$${plato.precio.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (plato.descripcion.isNotEmpty)
                                    Text(
                                      plato.descripcion,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.outline,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (plato) {
                            setState(() {
                              _selectedPlato = plato;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Por favor selecciona o crea un plato';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Botón de guardar
              Consumer<PedidoProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const CircularProgressIndicator();
                  }

                  return ElevatedButton(
                    onPressed: () => _submitForm(provider),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: Text(
                      widget.pedido == null
                          ? 'Crear Pedido'
                          : 'Actualizar Pedido',
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm(PedidoProvider provider) async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCliente == null || _selectedPlato == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor completa todos los campos'),
            ),
          );
        }
        return;
      }

      final pedido = Pedido(
        id: widget.pedido?.id ?? 0,
        numeroMesa: int.parse(_numeroMesaController.text),
        cliente: _selectedCliente!,
        plato: _selectedPlato!,
        fechaPedido: DateTime.now(),
      );

      bool success;
      if (widget.pedido == null) {
        success = await provider.addPedido(pedido);
      } else {
        success = await provider.editPedido(pedido.id, pedido);
      }

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.pedido == null
                    ? 'Pedido creado exitosamente'
                    : 'Pedido actualizado exitosamente',
              ),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'Error al procesar el pedido'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }
}
