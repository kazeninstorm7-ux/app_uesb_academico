
abstract class Pessoa {
  int _matricula = 0;
  String _nome = '';

  Pessoa({
    required int matricula,
    required String nome,
  }) {
    this.matricula = matricula;
    this.nome = nome;
  }

  // Getter e setter da matrícula.
  int get matricula => _matricula;

  set matricula(int valor) {
    if (valor <= 0) {
      throw ArgumentError('A matrícula deve ser maior que zero.');
    }
    _matricula = valor;
  }

  // Mantém compatibilidade com o aplicativo, que utiliza id.
  int get id => matricula;

  set id(int valor) {
    matricula = valor;
  }

  // Getter e setter do nome.
  String get nome => _nome;

  set nome(String valor) {
    if (valor.trim().isEmpty) {
      throw ArgumentError('O nome não pode ficar vazio.');
    }
    _nome = valor.trim();
  }
}

// Mixin responsável pelo ano letivo.
mixin Ano {
  late int _ano;

  int get ano => _ano;

  set ano(int valor) {
    if (valor < 2020 || valor > DateTime.now().year + 1) {
      throw ArgumentError('Ano letivo inválido.');
    }
    _ano = valor;
  }
}

// Classe Aluno herda de Pessoa e utiliza o mixin Ano.
class Aluno extends Pessoa with Ano {
  double _nota1 = 0.0;
  double _nota2 = 0.0;

  Aluno({
    required String nome,
    int? matricula,
    int? id,
    required int anoLetivo,
    double nota1 = 0.0,
    double nota2 = 0.0,
  }) : super(
          matricula: matricula ?? id ?? 0,
          nome: nome,
        ) {
    ano = anoLetivo;
    this.nota1 = nota1;
    this.nota2 = nota2;
  }

  // Getter e setter da primeira nota.
  double get nota1 => _nota1;

  set nota1(double valor) {
    if (!valor.isFinite || valor < 0 || valor > 10) {
      throw ArgumentError('A nota deve estar entre 0 e 10.');
    }
    _nota1 = valor;
  }

  // Getter e setter da segunda nota.
  double get nota2 => _nota2;

  set nota2(double valor) {
    if (!valor.isFinite || valor < 0 || valor > 10) {
      throw ArgumentError('A nota deve estar entre 0 e 10.');
    }
    _nota2 = valor;
  }

  // Calcula a média das duas notas.
  double get media => (nota1 + nota2) / 2;

  // Converte o objeto Aluno em Map.
  Map<String, dynamic> toMap() {
    return {
      'id': matricula,
      'matricula': matricula,
      'nome': nome,
      'ano': ano,
      'nota1': nota1,
      'nota2': nota2,
      'media': media,
    };
  }

  // Reconstrói um objeto Aluno a partir de um Map.
  factory Aluno.fromMap(Map<String, dynamic> map) {
    return Aluno(
      nome: map['nome'] ?? 'Sem nome',
      matricula: map['matricula'] ?? map['id'] ?? 1,
      anoLetivo: map['ano'] ?? DateTime.now().year,
      nota1: (map['nota1'] ?? 0.0).toDouble(),
      nota2: (map['nota2'] ?? 0.0).toDouble(),
    );
  }
}