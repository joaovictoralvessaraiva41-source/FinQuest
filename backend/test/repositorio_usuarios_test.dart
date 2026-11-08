import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/repositorios/repositorio_usuarios.dart';
import 'package:mysql_client_plus/exception.dart';
import 'package:test/test.dart';

class ClienteSqlRegistrador implements ClienteSql {
  String? instrucaoSql;
  List<Object?>? parametros;
  ResultadoSql resultado = ResultadoSql(
    linhas: [],
    identificadorInserido: BigInt.from(4),
  );
  Object? erro;

  @override
  Future<ResultadoSql> executarInstrucaoPreparada(
    String instrucaoSql,
    List<Object?> parametros,
  ) async {
    this.instrucaoSql = instrucaoSql;
    this.parametros = parametros;
    if (erro != null) throw erro!;
    return resultado;
  }
}

void main() {
  late ClienteSqlRegistrador instrucaoSql;
  late RepositorioUsuariosMySql usuarios;
  setUp(() {
    instrucaoSql = ClienteSqlRegistrador();
    usuarios = RepositorioUsuariosMySql(instrucaoSql);
  });

  test('inserção vincula os valores do usuário separadamente e retorna o ID gerado', () async {
    const nome = "Maria'); DROP TABLE usuarios; --";
    final usuario = await usuarios.criar(
      nomeCompleto: nome,
      enderecoEmail: 'maria@example.com',
      hashSenha: 'hash-de-teste',
    );
    expect(
      instrucaoSql.instrucaoSql,
      'INSERT INTO usuarios (nome_completo, email, hash_senha) VALUES (?, ?, ?)',
    );
    expect(instrucaoSql.parametros, [
      nome,
      'maria@example.com',
      'hash-de-teste',
    ]);
    expect(instrucaoSql.instrucaoSql, isNot(contains(nome)));
    expect(usuario.identificador, 4);
    expect(
      usuario.toJson().keys,
      unorderedEquals(['id', 'full_name', 'email']),
    );
  });
  test(
    'apenas a violação UNIQUE 1062 é tratada como e-mail duplicado',
    () async {
      instrucaoSql.erro = const MySQLServerException(
        'detalhes privados do banco de dados',
        1062,
      );
      await expectLater(
        usuarios.criar(
          nomeCompleto: 'Maria',
          enderecoEmail: 'maria@example.com',
          hashSenha: 'hash-de-teste',
        ),
        throwsA(isA<EmailDuplicado>()),
      );
      instrucaoSql.erro = const MySQLServerException(
        'detalhes privados do banco de dados',
        1146,
      );
      await expectLater(
        usuarios.criar(
          nomeCompleto: 'Maria',
          enderecoEmail: 'maria@example.com',
          hashSenha: 'hash-de-teste',
        ),
        throwsA(isA<MySQLServerException>()),
      );
    },
  );
  test(
    'consulta por e-mail vincula a entrada e mapeia as credenciais',
    () async {
      instrucaoSql.resultado = ResultadoSql(
        linhas: [
          {
            'id': '4',
            'nome_completo': 'Maria',
            'email': 'maria@example.com',
            'hash_senha': 'hash-de-teste',
          },
        ],
        identificadorInserido: BigInt.zero,
      );
      final registro = await usuarios.buscarPorEmail('maria@example.com');
      expect(
        instrucaoSql.instrucaoSql,
        'SELECT id, nome_completo, email, hash_senha FROM usuarios WHERE email = ? LIMIT 1',
      );
      expect(instrucaoSql.parametros, ['maria@example.com']);
      expect(registro!.hashSenha, 'hash-de-teste');
      expect(registro.usuario.identificador, 4);
      expect(registro.usuario.toJson(), {
        'id': 4,
        'full_name': 'Maria',
        'email': 'maria@example.com',
      });
    },
  );
  test('consulta de perfil nunca seleciona hash_senha', () async {
    expect(await usuarios.buscarPorId(4), isNull);
    expect(
      instrucaoSql.instrucaoSql,
      'SELECT id, nome_completo, email FROM usuarios WHERE id = ? LIMIT 1',
    );
    expect(instrucaoSql.parametros, [4]);
    expect(await usuarios.buscarPorEmail('desconhecido@example.com'), isNull);
  });
  test(
    'perfil mapeia colunas em português e preserva o contrato JSON público',
    () async {
      instrucaoSql.resultado = ResultadoSql(
        linhas: [
          {'id': '4', 'nome_completo': 'Maria', 'email': 'maria@example.com'},
        ],
        identificadorInserido: BigInt.zero,
      );
      final usuario = await usuarios.buscarPorId(4);
      expect(instrucaoSql.parametros, [4]);
      expect(usuario!.toJson(), {
        'id': 4,
        'full_name': 'Maria',
        'email': 'maria@example.com',
      });
    },
  );
}
