
import 'package:flutter_test/flutter_test.dart';
import 'package:teste_flutter_web/models/aluno.dart';

void main() {
  test('Deve criar um aluno corretamente', () {
    final aluno = Aluno(
      nome: 'Maria',
      id: 1,
      anoLetivo: DateTime.now().year,
      nota1: 8.5,
      nota2: 7.0,
    );

    expect(aluno.nome, 'Maria');
    expect(aluno.id, 1);
    expect(aluno.media, 7.75);
  });
}
