# FinQuest

MVP acadêmico de educação financeira: Flutter exportado do FlutterFlow, backend Dart com Shelf e MySQL local.

Cada integrante compartilha o código pelo GitHub, mas mantém seu próprio banco.
Cadastros, metas e economias de um computador não são sincronizados com os demais.

## Antes de publicar no GitHub

Existe uma chave de notícias embutida em `lib/backend/api_requests/api_calls.dart`.
Ela não foi alterada nesta preparação. Resolva essa pendência antes de publicar o código:
o `.gitignore` não esconde credenciais escritas dentro de arquivos de código-fonte.
Não compartilhe senhas, tokens de sessão, arquivos `.env` ou exportações com dados pessoais.

## 1. Preparar o computador

Versões de referência do ambiente em que o projeto foi validado:

| Ferramenta | Versão |
|---|---|
| Flutter stable | 3.47.9 |
| Dart, incluído no Flutter | 3.13.7 |
| MySQL Server | 8.0.46 |
| MySQL Workbench | 8.0 |
| Editor | VS Code |
| Navegador para desenvolvimento | Microsoft Edge |

Instale Git, Flutter, MySQL Server, MySQL Workbench e VS Code.
No VS Code, instale as extensões Flutter e Dart. Adicione a pasta `bin` do Flutter ao PATH.
Não é necessário instalar outro Dart separado do Flutter.

Abra um terminal PowerShell no VS Code e confira:

```powershell
git --version
flutter --version
dart --version
flutter doctor
flutter devices
```

Confirme que o Edge aparece nos dispositivos. O MySQL Server deve estar em execução;
o Workbench é a ferramenta usada para administrar esse servidor.

O backend exige Dart 3.13 ou superior, menor que 4. Use as versões de referência
para reduzir diferenças entre os computadores. Compartilhe os dois `pubspec.lock`;
não execute `pub upgrade` apenas para instalar o projeto.

## 2. Clonar e instalar as dependências

Substitua a URL abaixo pela URL real do repositório do grupo. O destino local será `FinQuest`.

```powershell
git clone https://github.com/SEU-GRUPO/FinQuest.git FinQuest
cd FinQuest
code .
flutter pub get
cd backend
dart pub get
cd ..
```

Execute esses comandos após o projeto ter sido publicado pelo grupo. Não há Docker,
Node.js, npm ou CI/CD necessários para este roteiro.

## 3. Criar a estrutura do banco no Workbench

1. Abra o Workbench e conecte-se ao seu MySQL local.
2. Use **File > Open SQL Script** e abra `database/finquest_estrutura.sql`.
3. Leia o arquivo e execute o script completo na sua instalação nova.
4. Atualize a lista **SCHEMAS** e confira o banco `finquest_BD`.

No Windows, o nome pode aparecer como `finquest_bd` devido à configuração padrão
de nomes do MySQL. Não altere a configuração do servidor para trocar essa aparência.

O script cria estas cinco tabelas, na ordem das dependências:

- `usuarios`
- `missoes`
- `metas_financeiras`
- `movimentacoes_poupanca`
- `progresso_missoes_usuarios`

Ele contém somente estrutura, com tipos, índices, chaves estrangeiras e CHECKs
preservados do dump real. Não insere usuários, hashes, missões, metas ou economias.
A presença da coluna `hash_senha` é parte da estrutura; não há hashes de contas no arquivo.

Execute-o somente em um banco novo, sem essas tabelas. Não é um script de atualização:
se uma tabela já existir, sua criação dará erro. O script não apaga nem substitui tabelas.
Não use o dump original em `backend/test/database/finquest_estrutural.sql` para instalar:
ele foi preservado como recebido e contém comandos de exclusão de tabelas.

A tela de missões ainda usa conteúdo demonstrativo no Flutter. As tabelas de missões
começam vazias; inserir linhas nelas não integra automaticamente essa tela.

## 4. Configurar o ambiente local do backend

Na raiz do projeto, copie o exemplo somente se ainda não existir um arquivo local:

```powershell
if (!(Test-Path -LiteralPath backend/.env)) {
    Copy-Item -LiteralPath backend/.env.example -Destination backend/.env
} else {
    Write-Host 'backend/.env já existe. Preserve-o e confira suas configurações.'
}
```

Edite `backend/.env` no seu computador e substitua apenas os exemplos de usuário
e senha pelas credenciais da sua conexão MySQL local:

```dotenv
DB_HOST=localhost
DB_PORT=3306
DB_USER=SEU_USUARIO_MYSQL
DB_PASSWORD=SUA_SENHA_LOCAL
DB_NAME=finquest_BD
PORT=3000
CORS_ALLOWED_ORIGINS=http://localhost:59107,http://127.0.0.1:59107
```

`DB_USER` e `DB_PASSWORD` são credenciais do MySQL, não as do cadastro no FinQuest.
O usuário MySQL precisa existir e ter acesso às tabelas desse banco. O script de estrutura
não cria contas administrativas do MySQL. Use as credenciais que você configurou localmente.

Nunca envie `backend/.env` pelo Git. O exemplo compartilhado contém apenas valores fictícios.
Variáveis do terminal têm prioridade sobre o arquivo: um `PORT` ou `DB_NAME` definido
em outra configuração pode substituir os valores acima. Reinicie o backend após editar o ambiente.

## 5. Iniciar o backend

Em um terminal na raiz:

```powershell
cd backend
dart run bin/servidor.dart
```

Deixe esse terminal aberto. Em outro terminal ou no navegador, confira:

```text
http://localhost:3000/health
```

Com a conexão funcionando, a resposta é HTTP 200:

```json
{"status":"ok","message":"API FinQuest funcionando!","database":"connected"}
```

HTTP 503 com `database: disconnected` indica falha na verificação do banco.
Confira o serviço MySQL, host, porta, credenciais, permissões e nome do banco.
O backend não cria a estrutura automaticamente.

## 6. Iniciar o Flutter Web

Em outro terminal, na raiz do projeto, execute:

```powershell
flutter run -d edge --web-port=59107
```

O Flutter usa `http://localhost:3000` como endereço padrão da API Web.
A porta fixa 59107 corresponde às origens permitidas do exemplo de CORS.
Não coloque barra final nas origens e não use `*`.

Se a porta 3000 estiver ocupada, identifique o processo ou combine outra porta com o grupo.
Se trocar a porta do backend, também informe a nova URL ao Flutter, usando
`--dart-define=FINQUEST_API_URL=http://localhost:NOVA_PORTA`.
Se trocar a porta Web, ajuste as origens CORS e reinicie o backend.

Esses endereços são locais: cada colega deve executar seu próprio backend e MySQL.

### Visualizar o FinQuest no modo celular

O FinQuest foi desenvolvido com interface para dispositivos móveis. Ao executar
o projeto no navegador, utilize a visualização de celular para trabalhar e testar as páginas.

1. Inicie o Flutter Web com `flutter run -d edge --web-port=59107`, conforme indicado acima.
2. No Microsoft Edge, pressione **F12** para abrir as Ferramentas do Desenvolvedor.
3. Pressione **Ctrl + Shift + M** para ativar a emulação de dispositivos móveis.
   Também é possível clicar no ícone de celular/tablet.
4. Selecione um dispositivo, como **iPhone 12** ou **iPhone 13**, se disponível,
   ou configure uma largura aproximada de **390 px**.
5. Mantenha a visualização em **modo vertical (retrato)** durante os testes das páginas.

**Importante:** o modo celular do navegador simula as dimensões da tela, mas não
substitui os testes em um dispositivo físico. Como o layout foi desenvolvido para
celular, a visualização em desktop pode apresentar diferenças ou problemas de responsividade.

## 7. Testar o fluxo do aplicativo

Use somente informações fictícias nos testes do grupo.

1. Cadastre uma conta com um e-mail de teste e senha de pelo menos oito caracteres.
2. Faça login e confira a saudação da Home.
3. Abra o Cofrinho e crie uma meta com categoria, valor e prazo válidos.
4. Confira os detalhes e registre uma economia, por exemplo R$ 0,10.
5. Volte ao Cofrinho e confira os valores atualizados.
6. Abra uma nova criação e confira os campos de nome e valor vazios.
7. Entre com outra conta e confira que ela não vê as metas da primeira.

Cada conta é criada no banco local. Não há usuários iniciais ou senhas compartilhadas.
Senhas são armazenadas como hashes Argon2id usando `serverpod_argon2`.
A autenticação usa sessões em memória por duas horas, sem JWT.
Reiniciar o backend elimina as sessões e exige novo login; as contas e metas permanecem no MySQL.
Fechar ou recarregar o Flutter também perde a sessão mantida somente em memória no cliente.

Notícias e cotações usam serviços externos e podem ficar indisponíveis independentemente do
cadastro e das metas. A pendência da chave de notícias está descrita no início deste documento.

## 8. Análise e testes sem MySQL real

Na raiz:

```powershell
flutter analyze
flutter test
```

Em outro terminal, dentro de `backend/`:

```powershell
$env:FINQUEST_TEST_MYSQL = '0'
dart analyze
dart test --reporter expanded
```

Os testes normais usam dados fictícios e dublês. A variável acima mantém desativado
o teste que consulta o MySQL real. A análise Flutter ainda apresenta avisos de código
gerado; consulte os detalhes antes de alterar páginas ou design.

## 9. Trabalhar com branches e pull requests

Uma branch separa sua tarefa do código principal. Um pull request permite que outro
integrante revise a mudança antes de juntá-la ao projeto.

Após o repositório existir, use o terminal na raiz, começando com sua pasta sem mudanças pendentes.
Os exemplos abaixo consideram `main` como branch principal:

```powershell
git switch main
git pull --ff-only
git switch -c tarefa/minha-alteracao
```

Faça sua tarefa, execute os testes e confira exatamente o que vai enviar:

```powershell
git status
git diff
git add caminho/do/arquivo
git commit -m "Descreve a alteração"
git push -u origin tarefa/minha-alteracao
```

Substitua o caminho e o nome da tarefa pelos reais. No GitHub, abra um pull request
da sua branch para `main`, descreva a mudança e os testes e peça revisão a um colega.
Depois da aprovação, o grupo pode fazer o merge.

Não inclua `.env`, dados pessoais, chaves, caches ou backups. O `.gitignore` ajuda
a excluir arquivos locais, mas não protege segredos escritos dentro do código.
Mudanças no banco local não são enviadas pelo Git; alterações futuras de estrutura
precisam de um script revisado e combinado com o grupo.

Mais detalhes do backend: [backend/README.md](backend/README.md).
