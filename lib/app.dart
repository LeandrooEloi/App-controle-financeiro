import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/db/banco_local.dart';

import 'data/dao/categoria_dao.dart';
import 'data/dao/transacao_dao.dart';
import 'data/dao/relatorio_dao.dart';
import 'data/dao/recorrencia_dao.dart';
import 'data/dao/orcamento_dao.dart';

import 'services/recorrencia_servico.dart';

import 'repositories/categoria_repositorio.dart';
import 'repositories/transacao_repositorio.dart';
import 'repositories/relatorio_repositorio.dart';
import 'repositories/recorrencia_repositorio.dart';
import 'repositories/orcamento_repositorio.dart';

import 'repositories/categoria_repositorio_impl.dart';
import 'repositories/transacao_repositorio_impl.dart';
import 'repositories/relatorio_repositorio_impl.dart';
import 'repositories/recorrencia_repositorio_impl.dart';
import 'repositories/orcamento_repositorio_impl.dart';

import 'viewmodels/categoria_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/transacao_viewmodel.dart';
import 'viewmodels/relatorio_viewmodel.dart';
import 'viewmodels/recorrencia_viewmodel.dart';
import 'viewmodels/orcamento_viewmodel.dart';

import 'view/home/home_view.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final banco = BancoLocal.instance;

    return MultiProvider(
      providers: [
        // Banco
        Provider<BancoLocal>.value(value: banco),

        // DAOs
        Provider<CategoriaDao>(create: (_) => CategoriaDao(banco)),
        Provider<TransacaoDao>(create: (_) => TransacaoDao(banco)),
        Provider<RelatorioDao>(create: (_) => RelatorioDao(banco)),
        Provider<RecorrenciaDao>(create: (_) => RecorrenciaDao(banco)),
        Provider<OrcamentoDao>(create: (_) => OrcamentoDao(banco)),

        // Services (MVP3)
        Provider<RecorrenciaServico>(
          create: (ctx) => RecorrenciaServico(
            ctx.read<BancoLocal>(),
            ctx.read<RecorrenciaDao>(),
          ),
        ),

        // Repositórios (interfaces)
        Provider<CategoriaRepositorio>(
          create: (ctx) => CategoriaRepositorioImpl(ctx.read<CategoriaDao>()),
        ),
        Provider<TransacaoRepositorio>(
          create: (ctx) => TransacaoRepositorioImpl(ctx.read<TransacaoDao>()),
        ),
        Provider<RelatorioRepositorio>(
          create: (ctx) => RelatorioRepositorioImpl(ctx.read<RelatorioDao>()),
        ),
        Provider<RecorrenciaRepositorio>(
          create: (ctx) => RecorrenciaRepositorioImpl(
            ctx.read<RecorrenciaDao>(),
            ctx.read<RecorrenciaServico>(),
          ),
        ),
        Provider<OrcamentoRepositorio>(
          create: (ctx) => OrcamentoRepositorioImpl(ctx.read<OrcamentoDao>()),
        ),

        // ViewModels
        ChangeNotifierProvider<HomeViewModel>(
          create: (ctx) => HomeViewModel(
            ctx.read<TransacaoRepositorio>(),
            ctx.read<RecorrenciaRepositorio>(),
          )..carregar(),
        ),

        ChangeNotifierProvider<CategoriaViewModel>(
          create: (ctx) => CategoriaViewModel(ctx.read<CategoriaRepositorio>()),
        ),

        // CORRETO: reaproveitar o previous (não criar instância nova no update)
        ChangeNotifierProxyProvider<HomeViewModel, TransacaoViewModel>(
          create: (ctx) => TransacaoViewModel(
            ctx.read<TransacaoRepositorio>(),
            ctx.read<HomeViewModel>(),
          ),
          update: (ctx, homeVm, previous) {
            previous!.atualizarHomeVm(homeVm);
            return previous;
          },
        ),

        ChangeNotifierProvider<RelatorioViewModel>(
          create: (ctx) => RelatorioViewModel(ctx.read<RelatorioRepositorio>()),
        ),

        ChangeNotifierProvider<RecorrenciaViewModel>(
          create: (ctx) => RecorrenciaViewModel(ctx.read<RecorrenciaRepositorio>()),
        ),

        ChangeNotifierProvider<OrcamentoViewModel>(
          create: (ctx) => OrcamentoViewModel(ctx.read<OrcamentoRepositorio>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'App Financeiro',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.green,
        ),
        home: const HomeView(),
      ),
    );
  }
}
