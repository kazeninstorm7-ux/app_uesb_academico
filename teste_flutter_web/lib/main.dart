
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/aluno.dart';
import 'services/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AppAcademico());
}

class AppAcademico extends StatelessWidget {
  const AppAcademico({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Acadêmico UESB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
      ),
      home: const TelaPrincipal(),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final _nomeController = TextEditingController();
  final _idController = TextEditingController();
  final _nota1Controller = TextEditingController();
  final _nota2Controller = TextEditingController();

  final DatabaseService _databaseService = DatabaseService();

  List<Aluno> _alunos = [];

  bool _carregando = false;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _atualizarLista();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _idController.dispose();
    _nota1Controller.dispose();
    _nota2Controller.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _atualizarLista() async {
    setState(() {
      _carregando = true;
    });

    try {
      final alunos = await _databaseService.listarAlunos();

      if (!mounted) return;

      setState(() {
        _alunos = alunos;
      });
    } catch (e) {
      _mostrarMensagem('Erro ao consultar alunos: $e');
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  Future<void> _cadastrar() async {
    final nome = _nomeController.text.trim();
    final id = int.tryParse(_idController.text.trim());

    final nota1 = double.tryParse(
      _nota1Controller.text.trim().replaceAll(',', '.'),
    );

    final nota2 = double.tryParse(
      _nota2Controller.text.trim().replaceAll(',', '.'),
    );

    if (nome.isEmpty) {
      _mostrarMensagem('Informe o nome do aluno.');
      return;
    }

    if (id == null || id <= 0) {
      _mostrarMensagem('Informe uma matrícula válida.');
      return;
    }

    if (nota1 == null ||
        nota2 == null ||
        !nota1.isFinite ||
        !nota2.isFinite ||
        nota1 < 0 ||
        nota1 > 10 ||
        nota2 < 0 ||
        nota2 > 10) {
      _mostrarMensagem('As notas devem estar entre 0 e 10.');
      return;
    }

    final aluno = Aluno(
      nome: nome,
      id: id,
      anoLetivo: DateTime.now().year,
      nota1: nota1,
      nota2: nota2,
    );

    setState(() {
      _salvando = true;
    });

    try {
      await _databaseService.salvarAluno(aluno);

      _nomeController.clear();
      _idController.clear();
      _nota1Controller.clear();
      _nota2Controller.clear();

      await _atualizarLista();

      if (!mounted) return;

      _mostrarMensagem('Aluno cadastrado com sucesso!');
    } catch (e) {
      _mostrarMensagem('Não foi possível cadastrar: $e');
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  Widget _campo({
    required String titulo,
    required TextEditingController controller,
    required String dica,
    TextInputType tipo = TextInputType.text,
  }) {
    return SizedBox(
      width: 220,
      child: TextField(
        controller: controller,
        keyboardType: tipo,
        decoration: InputDecoration(
          labelText: titulo,
          hintText: dica,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Acadêmico UESB'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            onPressed: _carregando ? null : _atualizarLista,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cadastro de Alunos',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 15,
                      runSpacing: 15,
                      children: [
                        _campo(
                          titulo: 'Nome do aluno',
                          controller: _nomeController,
                          dica: 'Digite o nome',
                        ),
                        _campo(
                          titulo: 'Matrícula',
                          controller: _idController,
                          dica: 'Número da matrícula',
                          tipo: TextInputType.number,
                        ),
                        _campo(
                          titulo: 'Nota 1',
                          controller: _nota1Controller,
                          dica: 'Nota de 0 a 10',
                          tipo: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        _campo(
                          titulo: 'Nota 2',
                          controller: _nota2Controller,
                          dica: 'Nota de 0 a 10',
                          tipo: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    FilledButton.icon(
                      onPressed: _salvando ? null : _cadastrar,
                      icon: const Icon(Icons.save),
                      label: Text(
                        _salvando ? 'Salvando...' : 'Salvar no Firebase',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              'Alunos Cadastrados',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 12),

            if (_carregando)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (_alunos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Nenhum aluno cadastrado.'),
              )
            else
              Card(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Matrícula')),
                      DataColumn(label: Text('Nome')),
                      DataColumn(label: Text('Nota 1')),
                      DataColumn(label: Text('Nota 2')),
                      DataColumn(label: Text('Média Final')),
                    ],
                    rows: _alunos.map((aluno) {
                      return DataRow(
                        cells: [
                          DataCell(Text(aluno.id.toString())),
                          DataCell(Text(aluno.nome)),
                          DataCell(Text(aluno.nota1.toStringAsFixed(1))),
                          DataCell(Text(aluno.nota2.toStringAsFixed(1))),
                          DataCell(Text(aluno.media.toStringAsFixed(1))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
