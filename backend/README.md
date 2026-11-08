# Backend Dart do FinQuest

API local com Shelf e MySQL. O roteiro completo de instalação no Windows e VS Code
está no [README principal](../README.md). Execute os comandos desta página em `backend/`.

## Versões e dependências

Referências: Flutter 3.47.9, Dart 3.13.7 e MySQL 8.0.46.
O pacote `finquest_servidor` exige Dart >=3.13.0 e <4.0.0.
As versões resolvidas estão em `pubspec.lock`.

- `shelf` e `shelf_router`: servidor e rotas HTTP.
- `mysql_client_plus`: conexão e instruções SQL preparadas.
- `dotenv`: leitura da configuração local.
- `serverpod_argon2`: geração e verificação de hashes Argon2id.
- `test`: testes automatizados.

O backend não depende de Node.js, npm ou Docker.

## Banco e configuração

Antes de iniciar, crie a estrutura pelo Workbench usando
[`database/finquest_estrutura.sql`](../database/finquest_estrutura.sql).
Use uma instalação nova, sem as tabelas existentes. O arquivo não é uma migração
e não contém dados iniciais nem comandos para apagar tabelas.

São cinco tabelas: `usuarios`, `missoes`, `metas_financeiras`,
`movimentacoes_poupanca` e `progresso_missoes_usuarios`.
Cada integrante mantém seu próprio banco; não há sincronização de dados pelo GitHub.

Copie `.env.example` para `.env` somente se o arquivo local ainda não existir.
Configure suas credenciais do MySQL, sem compartilhá-las:

```dotenv
DB_HOST=localhost
DB_PORT=3306
DB_USER=SEU_USUARIO_MYSQL
DB_PASSWORD=SUA_SENHA_LOCAL
DB_NAME=finquest_BD
PORT=3000
CORS_ALLOWED_ORIGINS=http://localhost:59107,http://127.0.0.1:59107
```

O usuário MySQL deve existir e ter acesso ao banco. O cadastro no aplicativo cria
um registro em `usuarios`, não uma conta administrativa do MySQL.
Variáveis do processo têm prioridade sobre `.env`. O arquivo local não deve ir para o Git.
No Windows, o nome do banco pode aparecer como `finquest_bd`; preserve a configuração do servidor.

## Executar

```powershell
dart pub get
dart run bin/servidor.dart
```

O servidor escuta na interface local, porta 3000. Deixe o terminal aberto e encerre com Ctrl+C.
A conexão é aberta sob demanda. Não há criação automática de tabelas nem migração de esquema.

Confira [http://localhost:3000/health](http://localhost:3000/health):

```json
{"status":"ok","message":"API FinQuest funcionando!","database":"connected"}
```

Falha na verificação retorna HTTP 503 com `status: error` e `database: disconnected`.
Confira MySQL, permissões, banco e configuração local antes de testar cadastro e metas.

Para executar o cliente, abra outro terminal na raiz do projeto:

```powershell
flutter run -d edge --web-port=59107
```

## Sessões e senhas

`ServicoSessoes`, em `lib/servicos/servico_token.dart`, mantém um
`Map<String, Sessao>` compartilhado entre login e rotas protegidas.
Tokens contêm 32 bytes de `Random.secure()` convertidos em hexadecimal.
As sessões expiram em duas horas e são perdidas quando o servidor reinicia.
O cliente envia `Authorization: Bearer TOKEN`; o servidor também verifica se o usuário existe.

Não é necessário configurar JWT ou chave de assinatura. Tokens JWT antigos não são aceitos.
Não há endpoint de logout; sair no Flutter limpa o estado local.

`GeradorHashSenhaArgon2` usa `Argon2.load()`, `hash()` e `verify()`
de `serverpod_argon2`, mantendo o cálculo em `Isolate.run`.
A política permanece Argon2id v19, memória de 19 MiB, duas iterações,
paralelismo 1, sal de 16 bytes e hash de 32 bytes.
O formato PHC tem 97 caracteres e cabe no `hash_senha VARCHAR(255)`.
Hashes gerados pela implementação anterior foram verificados com senhas fictícias.
Não há migração ou reescrita de hashes existentes.

## Rotas

| Método | Caminho | Finalidade |
|---|---|---|
| GET | /health | Verificação do banco |
| POST | /auth/register | Cadastro |
| POST | /auth/login | Login e criação de sessão |
| GET | /auth/me | Perfil público |
| POST | /goals | Criar meta |
| GET | /goals | Listar metas da conta |
| GET | `/goals/<id>` | Detalhar meta |
| POST | `/goals/<id>/savings` | Registrar economia |
| GET | /savings/recent | Até cinco economias recentes |
| DELETE | `/goals/<id>` | Excluir meta e histórico |

Cadastro recebe `full_name`, `email` e `password`.
Nome: até 150 caracteres; e-mail: até 255; senha de cadastro: pelo menos
oito caracteres e no máximo 1.024 bytes UTF-8, sem aparar espaços.
O corpo JSON tem limite de 16.384 bytes.

Login recebe `email` e `password`, retorna HTTP 200 com `message`, `token`,
`user` e `expires_at` em ISO 8601 UTC. O perfil retorna apenas `user`.
Senha incorreta e e-mail desconhecido recebem o mesmo HTTP 401.
Sessão ausente, inválida, expirada ou de usuário inexistente retorna
HTTP 401, `{"message":"Não autorizado"}` e `WWW-Authenticate: Bearer`.
As respostas JSON usam `cache-control: no-store` e não expõem hashes ou detalhes internos.

## Integridade e CORS

Consultas usam parâmetros separados dos valores SQL. Valores monetários são
transportados em texto decimal e calculados em centavos inteiros.
A exclusão verifica InnoDB e relacionamentos, bloqueia a meta com `FOR UPDATE`,
confere o proprietário e remove economias antes da meta, na mesma transação.
A relação das economias exige `ON DELETE RESTRICT` e `ON UPDATE CASCADE`.
Falhas provocam tentativa de rollback. Não há repetição automática de escritas.

CORS permite apenas as origens configuradas e os métodos GET, POST e DELETE.
O preflight aceita Authorization e Content-Type. Use as portas do exemplo;
não use origem curinga ou barra final.

## Testes sem MySQL real

```powershell
$env:FINQUEST_TEST_MYSQL = '0'
dart analyze
dart test --reporter expanded
```

Os testes normais usam usuários fictícios e dublês; não precisam de um banco real.
O teste de integração que abre conexão fica desativado nessa configuração.

## Arquivos principais

- `bin/servidor.dart`: inicialização e encerramento.
- `lib/aplicacao.dart`: composição das rotas.
- `lib/configuracao/banco_de_dados.dart`: conexão, fila e transações.
- `lib/repositorios/`: consultas SQL.
- `lib/rotas/`: entradas e respostas HTTP.
- `lib/servicos/`: autenticação, sessões e proteção de senhas.

O catálogo e o progresso das missões ainda não possuem integração HTTP implementada.
Não inclua dados pessoais em scripts SQL ou credenciais em arquivos compartilhados.
