
import 'package:flutter_test/flutter_test.dart';
import 'package:teste_flutter_web/models/aluno.dart';

void main() {
  group('Testes da classe Aluno', () {
    test('Deve calcular a média corretamente', () {
      final aluno = Aluno(
        nome: 'Maria',
        id: 1,
        anoLetivo: DateTime.now().year,
        nota1: 8.0,
        nota2: 6.0,
      );

      expect(aluno.media, 7.0);
    });

    test('Deve rejeitar matrícula inválida', () {
      expect(
        () => Aluno(
          nome: 'João',
          id: 0,
          anoLetivo: DateTime.now().year,
        ),
        throwsArgumentError,
      );
    });

    test('Deve rejeitar ano letivo inválido', () {
      expect(
        () => Aluno(
          nome: 'Ana',
          id: 2,
          anoLetivo: 2019,
        ),
        throwsArgumentError,
      );
    });

    test('Deve converter aluno para Map e recuperar os dados', () {
      final aluno = Aluno(
        nome: 'Carlos',
        id: 3,
        anoLetivo: DateTime.now().year,
        nota1: 9.0,
        nota2: 8.0,
      );

      final mapa = aluno.toMap();
      final alunoRecuperado = Aluno.fromMap(mapa);

      expect(alunoRecuperado.nome, 'Carlos');
      expect(alunoRecuperado.id, 3);
      expect(alunoRecuperado.nota1, 9.0);
      expect(alunoRecuperado.nota2, 8.0);
      expect(alunoRecuperado.media, 8.5);
    });

    test('Deve realizar a demonstração prática do Marco 2.1', () {
      final aluno = Aluno(
        nome: 'Maria',
        matricula: 1234,
        anoLetivo: 2026,
        nota1: 8.0,
        nota2: 6.0,
      );

      expect(aluno.nome, 'Maria');
      expect(aluno.matricula, 1234);
      expect(aluno.ano, 2026);
      expect(aluno.media, 7.0);

      final mapa = aluno.toMap();

      expect(mapa['nome'], 'Maria');
      expect(mapa['matricula'], 1234);
      expect(mapa['ano'], 2026);
      expect(mapa['nota1'], 8.0);
      expect(mapa['nota2'], 6.0);
      expect(mapa['media'], 7.0);

      final alunoRecuperado = Aluno.fromMap(mapa);

      expect(alunoRecuperado.nome, 'Maria');
      expect(alunoRecuperado.matricula, 1234);
      expect(alunoRecuperado.ano, 2026);
      expect(alunoRecuperado.media, 7.0);
    });
  });
}
