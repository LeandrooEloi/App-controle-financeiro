import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/db/banco_local.dart';

import 'data/dao/categoria_dao.dart';
import 'data/dao/transacao_dao.dart';
import 'data/dao/relatorio_dao.dart';
import 'data/dao/recorrencia_dao.dart';
import 'data/dao/orcamento_dao.dart';
import 'data/dao/meta_dao.dart';

import 'services/recorrencia_servico.dart';
import 'services/exportacao_csv_servico.dart';
import 'services/exportacao_pdf_servico.dart';

import 'repositories/categoria_repositorio.dart';
import 'repositories/transacao_repositorio.dart';
import 'repositories/relatorio_repositorio.dart';
import 'repositories/recorrencia_repositorio.dart';
import 'repositories/orcamento_repositorio.dart';
import 'repositories/meta_repositorio.dart';

import 'repositories/categoria_repositorio_impl.dart';
import 'repositories/transacao_repositorio_impl.dart';
import 'repositories/relatorio_repositorio_impl.dart';
import 'repositories/recorrencia_repositorio_impl.dart';
import 'repositories/orcamento_repositorio_impl.dart';
import 'repositories/meta_repositorio_impl.dart';

import 'viewmodels/categoria_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/transacao_viewmodel.dart';
import 'viewmodels/relatorio_viewmodel.dart';
import 'viewmodels/recorrencia_viewmodel.dart';
import 'viewmodels/orcamento_viewmodel.dart';
import 'viewmodels/meta_viewmodel.dart';
import 'viewmodels/exportacao_viewmodel.dart';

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
        Provider<MetaDao>(create: (_) => MetaDao(banco)),

        // Services
        Provider<RecorrenciaServico>(
          create: (ctx) => RecorrenciaServico(
            ctx.read<BancoLocal>(),
            ctx.read<RecorrenciaDao>(),
          ),
        ),

        // MVP5 (Exportação)
        Provider<ExportacaoCsvServico>(create: (_) => ExportacaoCsvServico()),
        Provider<ExportacaoPdfServico>(create: (_) => ExportacaoPdfServico()),

        // Repositórios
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
        Provider<MetaRepositorio>(
          create: (ctx) => MetaRepositorioImpl(
            ctx.read<MetaDao>(),
            ctx.read<TransacaoRepositorio>(),
          ),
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

        // TransacaoViewModel depende do HomeViewModel
        ChangeNotifierProxyProvider<HomeViewModel, TransacaoViewModel>(
          create: (ctx) => TransacaoViewModel(
            ctx.read<TransacaoRepositorio>(),
            ctx.read<HomeViewModel>(),
          ),
          update: (ctx, homeVm, previous) {
            if (previous == null) {
              return TransacaoViewModel(
                ctx.read<TransacaoRepositorio>(),
                homeVm,
              );
            }
            previous.atualizarHomeVm(homeVm);
            return previous;
          },
        ),

        ChangeNotifierProvider<RelatorioViewModel>(
          create: (ctx) => RelatorioViewModel(ctx.read<RelatorioRepositorio>()),
        ),

        ChangeNotifierProvider<RecorrenciaViewModel>(
          create: (ctx) =>
              RecorrenciaViewModel(ctx.read<RecorrenciaRepositorio>()),
        ),

        ChangeNotifierProvider<OrcamentoViewModel>(
          create: (ctx) => OrcamentoViewModel(ctx.read<OrcamentoRepositorio>()),
        ),

        ChangeNotifierProvider<MetaViewModel>(
          create: (ctx) => MetaViewModel(ctx.read<MetaRepositorio>()),
        ),

        // MVP5: ExportacaoViewModel
        ChangeNotifierProvider<ExportacaoViewModel>(
          create: (ctx) => ExportacaoViewModel(
            transacaoRepositorio: ctx.read<TransacaoRepositorio>(),
            csvServico: ctx.read<ExportacaoCsvServico>(),
            pdfServico: ctx.read<ExportacaoPdfServico>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'App Financeiro',

        // Tema claro
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.light,
          ),
        ),

        // Tema escuro
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.dark,
          ),
        ),

        // Segue o tema do sistema (celular)
        themeMode: ThemeMode.system, // [web:101]

        home: const HomeView(),
      ),
    );
  }
}
