import 'dart:convert';

import 'package:finquest_servidor/aplicacao.dart';
import 'package:finquest_servidor/servicos/servico_autenticacao.dart';
import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'apoio/dubles_autenticacao.dart';

void main() {
  late UsuariosEmMemoria usuarios;
  late DubleGeradorHashSenha geradorHashSenha;
  late ServicoSessoes sessoes;
  late DateTime agora;
  late Handler aplicacao;
  final valido = <String, Object>{
    'full_name': ' Maria Silva ',
    'email': ' Maria@Example.COM ',
    'password': 'SenhaDeExemplo123!',
  };

  setUp(() {
    usuarios = UsuariosEmMemoria();
    geradorHashSenha = DubleGeradorHashSenha();
    agora = DateTime.utc(2030, 1, 1);
    sessoes = ServicoSessoes(agora: () => agora);
    aplicacao = criarAplicacao(
      autenticacao: ServicoAutenticacao(usuarios, geradorHashSenha, sessoes),
      verificarConexao: () async {},
      origensCorsPermitidas: 'http://localhost:8080',
    );
  });

  Future<Response> enviarPost(String caminho, Object? corpo) async => aplicacao(
    Request(
      'POST',
      Uri.parse('http://localhost$caminho'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(corpo),
    ),
  );
  Future<Response> consultarPerfil([String? autorizacao]) async => aplicacao(
    Request(
      'GET',
      Uri.parse('http://localhost/auth/me'),
      headers: {if (autorizacao != null) 'authorization': autorizacao},
    ),
  );

  test('cadastro normaliza os campos, armazena um hash e expõe apenas campos públicos', () async {
    final resposta = await enviarPost('/auth/register', valido);
    expect(resposta.statusCode, 201);
    expect(jsonDecode(await resposta.readAsString()), {
      'message': 'Usuário cadastrado com sucesso',
      'user': {
        'id': 1,
        'full_name': 'Maria Silva',
        'email': 'maria@example.com',
      },
    });
    expect(usuarios.registros[1]!.hashSenha, isNot(valido['password']));
  });

  final cadastrosInvalidos = <String, Object?>{
    'campos ausentes': {},
    'senha ausente': {'full_name': 'Maria', 'email': 'maria@example.com'},
    'tipo inválido para o nome': {...valido, 'full_name': 123},
    'tipo inválido para o e-mail': {...valido, 'email': <Object?>[]},
    'tipo inválido para a senha': {...valido, 'password': true},
    'campo nulo': {...valido, 'email': null},
    'nome em branco': {...valido, 'full_name': '   '},
    'nome muito longo': {...valido, 'full_name': 'a' * 151},
    'caracteres de controle no nome': {...valido, 'full_name': 'Maria\nSilva'},
    'e-mail inválido': {...valido, 'email': 'email-invalido'},
    'pontos consecutivos no e-mail': {...valido, 'email': 'a..b@example.com'},
    'e-mail muito longo': {...valido, 'email': '${'a' * 250}@example.com'},
    'senha muito curta': {...valido, 'password': '1234567'},
    'senha acima do limite de tamanho': {...valido, 'password': 'a' * 1025},
    'corpo em formato de lista': [],
    'corpo nulo': null,
  };
  for (final entrada in cadastrosInvalidos.entries) {
    test('cadastro rejeita ${entrada.key}', () async {
      final resposta = await enviarPost('/auth/register', entrada.value);
      expect(resposta.statusCode, 400);
      expect(usuarios.registros, isEmpty);
    });
  }

  test('e-mail normalizado duplicado retorna 409 sem nova inserção', () async {
    await enviarPost('/auth/register', valido);
    final resposta = await enviarPost('/auth/register', {
      ...valido,
      'email': 'MARIA@example.com',
    });
    expect(resposta.statusCode, 409);
    expect(usuarios.registros.length, 1);
  });

  test('JSON malformado, UTF-8 inválido, corpo excessivo e tipo de conteúdo incorreto retornam 400', () async {
    for (final corpo in <Object>[
      '{invalido',
      [255],
      ' ' * 16385,
    ]) {
      final resposta = await aplicacao(
        Request(
          'POST',
          Uri.parse('http://localhost/auth/register'),
          headers: {'content-type': 'application/json'},
          body: corpo,
        ),
      );
      expect(resposta.statusCode, 400);
    }
    final resposta = await aplicacao(
      Request(
        'POST',
        Uri.parse('http://localhost/auth/register'),
        headers: {'content-type': 'text/plain'},
        body: jsonEncode(valido),
      ),
    );
    expect(resposta.statusCode, 400);
  });

  test('autenticação cria uma sessão válida por duas horas e não retorna campos de senha', () async {
    await enviarPost('/auth/register', valido);
    final resposta = await enviarPost('/auth/login', {
      'email': ' MARIA@EXAMPLE.COM ',
      'password': valido['password'],
    });
    expect(resposta.statusCode, 200);
    final corpo =
        jsonDecode(await resposta.readAsString()) as Map<String, dynamic>;
    expect(
      corpo.keys,
      unorderedEquals(['message', 'token', 'user', 'expires_at']),
    );
    expect(corpo['message'], 'Autenticação realizada com sucesso');
    expect(sessoes.consultar(corpo['token'] as String).usuarioId, 1);
    expect(corpo['user'], {
      'id': 1,
      'full_name': 'Maria Silva',
      'email': 'maria@example.com',
    });
    expect(corpo['token'], matches(r'^[0-9a-f]{64}$'));
    expect(
      corpo['expires_at'],
      agora.add(const Duration(hours: 2)).toIso8601String(),
    );
    expect(resposta.headers['cache-control'], 'no-store');
  });

  test(
    'e-mail desconhecido e senha incorreta recebem respostas 401 idênticas',
    () async {
      await enviarPost('/auth/register', valido);
      final senhaIncorreta = await enviarPost('/auth/login', {
        'email': 'maria@example.com',
        'password': 'incorreta',
      });
      final desconhecido = await enviarPost('/auth/login', {
        'email': 'desconhecido@example.com',
        'password': 'incorreta',
      });
      expect(senhaIncorreta.statusCode, 401);
      expect(desconhecido.statusCode, 401);
      expect(
        await senhaIncorreta.readAsString(),
        await desconhecido.readAsString(),
      );
      expect(geradorHashSenha.quantidadeVerificacoes, 2);
    },
  );

  test(
    'autenticação rejeita credenciais ausentes e tipos JSON incorretos',
    () async {
      for (final corpo in <Map<String, Object?>>[
        {},
        {'email': 'maria@example.com'},
        {'email': 123, 'password': 'senha'},
        {'email': 'maria@example.com', 'password': ''},
      ]) {
        expect((await enviarPost('/auth/login', corpo)).statusCode, 400);
      }
    },
  );

  test('perfil aceita um token verificado e retorna apenas campos públicos do usuário', () async {
    await enviarPost('/auth/register', valido);
    final resposta = await consultarPerfil('Bearer ${sessoes.criar(1)}');
    expect(resposta.statusCode, 200);
    expect(jsonDecode(await resposta.readAsString()), {
      'user': {
        'id': 1,
        'full_name': 'Maria Silva',
        'email': 'maria@example.com',
      },
    });
  });

  test('perfil rejeita tokens ausentes, malformados e inexistentes', () async {
    for (final cabecalho in [
      null,
      'Basic credenciais',
      'Bearer malformado',
      'Bearer ${ServicoSessoes().criar(1)}',
    ]) {
      final resposta = await consultarPerfil(cabecalho);
      expect(resposta.statusCode, 401);
      expect(resposta.headers['www-authenticate'], 'Bearer');
    }
  });

  test('perfil rejeita um token válido para um usuário inexistente', () async {
    expect(
      (await consultarPerfil('Bearer ${sessoes.criar(999)}')).statusCode,
      401,
    );
  });

  test(
    'perfil rejeita uma sessão expirada antes de consultar o usuário',
    () async {
      final expirado = sessoes.criar(1);
      agora = agora.add(const Duration(hours: 2));
      usuarios.indisponivel = true;
      final resposta = await consultarPerfil('Bearer $expirado');
      expect(resposta.statusCode, 401);
      expect(resposta.headers['www-authenticate'], 'Bearer');
      expect(resposta.headers['cache-control'], 'no-store');
      expect(await resposta.readAsString(), '{"message":"Não autorizado"}');
    },
  );

  test(
    'falhas inesperadas no repositório retornam apenas uma mensagem genérica',
    () async {
      usuarios.indisponivel = true;
      final resposta = await enviarPost('/auth/register', valido);
      expect(resposta.statusCode, 500);
      expect(
        await resposta.readAsString(),
        '{"message":"Erro interno do servidor"}',
      );
      expect(
        (await enviarPost('/auth/login', {
          'email': 'a@example.com',
          'password': 'senha',
        })).statusCode,
        500,
      );
      expect(
        (await consultarPerfil('Bearer ${sessoes.criar(1)}')).statusCode,
        500,
      );
    },
  );

  test(
    'rota /health continua funcionando na aplicação com as rotas integradas',
    () async {
      final resposta = await aplicacao(
        Request('GET', Uri.parse('http://localhost/health')),
      );
      expect(resposta.statusCode, 200);
      expect(jsonDecode(await resposta.readAsString()), {
        'status': 'ok',
        'message': 'API FinQuest funcionando!',
        'database': 'connected',
      });
    },
  );

  test(
    'CORS permite apenas as origens configuradas e os cabeçalhos esperados',
    () async {
      final permitida = await aplicacao(
        Request(
          'OPTIONS',
          Uri.parse('http://localhost/auth/me'),
          headers: {
            'origin': 'http://localhost:8080',
            'access-control-request-method': 'GET',
            'access-control-request-headers': 'Authorization, Content-Type',
          },
        ),
      );
      expect(permitida.statusCode, 204);
      expect(
        permitida.headers['access-control-allow-origin'],
        'http://localhost:8080',
      );
      final negada = await aplicacao(
        Request(
          'GET',
          Uri.parse('http://localhost/health'),
          headers: {'origin': 'http://origem-nao-permitida.example'},
        ),
      );
      expect(negada.statusCode, 403);
      expect(
        negada.headers.containsKey('access-control-allow-origin'),
        isFalse,
      );
      final respostaRecebida = await aplicacao(
        Request(
          'GET',
          Uri.parse('http://localhost/health'),
          headers: {'origin': 'http://localhost:8080'},
        ),
      );
      expect(
        respostaRecebida.headers['content-type'],
        'application/json; charset=utf-8',
      );
      expect(
        respostaRecebida.headers['access-control-allow-origin'],
        'http://localhost:8080',
      );
    },
  );
}
