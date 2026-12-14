
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aluno.dart';

class DatabaseService {
  // Instância única do serviço (Singleton)
  static final DatabaseService _instancia = DatabaseService._interno();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Construtor privado
  DatabaseService._interno();

  // Retorna sempre a mesma instância
  factory DatabaseService() {
    return _instancia;
  }

  // Referência à coleção de alunos
  CollectionReference<Map<String, dynamic>> get _alunosRef =>
      _firestore.collection('alunos');

  // Salva um aluno no Firestore
  Future<void> salvarAluno(Aluno aluno) async {
    try {
      final documento = _alunosRef.doc(aluno.id.toString());

      await _firestore.runTransaction((transacao) async {
        final existente = await transacao.get(documento);

        if (existente.exists) {
          throw StateError('Já existe um aluno com essa matrícula.');
        }

        transacao.set(documento, aluno.toMap());
      });
    } catch (e) {
      throw Exception('Erro ao salvar aluno: $e');
    }
  }

  // Lista os alunos cadastrados
  Future<List<Aluno>> listarAlunos() async {
    try {
      final consulta = await _alunosRef.get();

      return consulta.docs.map((documento) {
        return Aluno.fromMap(documento.data());
      }).toList();
    } catch (e) {
      throw Exception('Erro ao listar alunos: $e');
    }
  }
}
