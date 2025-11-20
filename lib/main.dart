import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'data/datasources/pedido_remote_data_source.dart';
import 'data/repositories/pedido_repository_impl.dart';
import 'domain/usecases/pedido_usecases.dart';
import 'presentation/providers/pedido_provider.dart';
import 'presentation/pages/pedido_list_page.dart';
import 'presentation/themes/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<http.Client>(create: (context) => http.Client()),
        Provider<PedidoRemoteDataSource>(
          create: (context) =>
              PedidoRemoteDataSourceImpl(client: context.read<http.Client>()),
        ),
        Provider<PedidoRepositoryImpl>(
          create: (context) => PedidoRepositoryImpl(
            remoteDataSource: context.read<PedidoRemoteDataSource>(),
          ),
        ),
        ChangeNotifierProvider<PedidoProvider>(
          create: (context) {
            final repository = context.read<PedidoRepositoryImpl>();
            return PedidoProvider(
              getPedidos: GetPedidos(repository),
              getPedidoById: GetPedidoById(repository),
              createPedido: CreatePedido(repository),
              updatePedido: UpdatePedido(repository),
              deletePedido: DeletePedido(repository),
            );
          },
        ),
      ],
      child: MaterialApp(
        title: 'Restaurante App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const PedidoListPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
