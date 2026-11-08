import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:test/test.dart';

void main() {
  late DateTime agora;
  late ServicoSessoes sessoes;

  setUp(() {
    agora = DateTime.utc(2030, 1, 1);
    sessoes = ServicoSessoes(agora: () => agora);
  });

  test('cria tokens hexadecimais distintos com 32 bytes aleatórios', () {
    final tokens = <String>{};
    for (var i = 0; i < 100; i++) {
      final token = sessoes.criar(4);
      expect(token, matches(r'^[0-9a-f]{64}$'));
      tokens.add(token);
    }
    expect(tokens.length, 100);
  });

  test('associa usuário e expiração UTC de duas horas', () {
    final token = sessoes.criar(4);
    final sessao = sessoes.consultar(token);
    expect(sessao.usuarioId, 4);
    expect(sessao.expiraEm.isUtc, isTrue);
    expect(sessao.expiraEm, agora.add(const Duration(hours: 2)));
    expect(sessao.expirou(agora), isFalse);
  });

  test('sessões de usuários diferentes permanecem isoladas', () {
    final primeira = sessoes.criar(1);
    final segunda = sessoes.criar(2);
    expect(sessoes.consultar(primeira).usuarioId, 1);
    expect(sessoes.consultar(segunda).usuarioId, 2);
  });

  test('rejeita identificadores não positivos', () {
    expect(() => sessoes.criar(0), throwsArgumentError);
    expect(() => sessoes.criar(-1), throwsArgumentError);
  });

  test('rejeita token malformado, inexistente e formato JWT antigo', () {
    for (final token in [
      '',
      'abc',
      'g' * 64,
      'a' * 64,
      'cabecalho.conteudo.assinatura',
    ]) {
      expect(() => sessoes.consultar(token), throwsA(isA<TokenInvalido>()));
    }
  });

  test('aceita antes do limite e rejeita exatamente na expiração', () {
    final token = sessoes.criar(1);
    agora = agora
        .add(const Duration(hours: 2))
        .subtract(const Duration(microseconds: 1));
    expect(sessoes.consultar(token).usuarioId, 1);
    agora = agora.add(const Duration(microseconds: 1));
    expect(() => sessoes.consultar(token), throwsA(isA<TokenInvalido>()));
  });

  test('remove expiradas e preserva sessões ainda válidas', () {
    final antiga = sessoes.criar(1);
    agora = agora.add(const Duration(hours: 1));
    final recente = sessoes.criar(2);
    agora = agora.add(const Duration(hours: 1));
    sessoes.removerExpiradas();
    expect(sessoes.consultar(recente).usuarioId, 2);
    agora = agora.subtract(const Duration(hours: 1));
    expect(() => sessoes.consultar(antiga), throwsA(isA<TokenInvalido>()));
  });

  test('nova instância não reconhece sessão anterior ao reinício', () {
    final token = sessoes.criar(1);
    final reiniciado = ServicoSessoes(agora: () => agora);
    expect(() => reiniciado.consultar(token), throwsA(isA<TokenInvalido>()));
  });
}
