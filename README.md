
# Como executar o FinQuest

Este guia apresenta as etapas necessárias para executar o FinQuest localmente no Windows, utilizando **Flutter Web no Microsoft Edge**, backend em Dart/Shelf e banco de dados MySQL.

## 1. Pré-requisitos

Antes de iniciar, é necessário ter instalado:

- Flutter SDK, com Dart incluído. O backend exige Dart >=3.13.0 e <4.0.0.
- MySQL Server.
- Microsoft Edge.
- MySQL Workbench ou outra ferramenta para executar os scripts SQL.

O **Git é opcional** e será necessário apenas se você optar por clonar o repositório.

Verifique se o Flutter está configurado corretamente:

```powershell
flutter doctor
```

Confirme também a versão do Dart e a disponibilidade do Edge:

```powershell
dart --version
flutter devices
```

## 2. Baixar o projeto

Existem duas formas de obter o código-fonte do FinQuest.

**Opção 1 — Baixar como ZIP**

1. Acesse o repositório do FinQuest no GitHub.
2. Clique em **Code → Download ZIP**.
3. Extraia o arquivo em uma pasta do computador.
4. Abra a pasta extraída que contém `pubspec.yaml`, `lib/`, `backend/` e `database/`.

**Opção 2 — Clonar com Git**

Abra um terminal e execute:

```powershell
git clone URL_DO_REPOSITORIO FinQuest_entregar
```

Depois, entre na pasta do projeto:

```powershell
cd FinQuest_entregar
```

Substitua `URL_DO_REPOSITORIO` pelo endereço real do repositório.

Em qualquer uma das opções, as próximas etapas devem ser realizadas a partir da pasta principal do projeto, onde está o arquivo `pubspec.yaml`.

## 3. Configurar o banco de dados

Inicie o MySQL e execute os scripts SQL disponíveis na pasta `database`, nesta ordem:

1. `database/finquest_db.sql` — cria a estrutura do banco `finquest_BD`.
2. `database/finquest_dados_iniciais.sql` — cadastra as três missões iniciais.

Os scripts podem ser executados por uma ferramenta de gerenciamento do MySQL, como o MySQL Workbench, utilizando um usuário com as permissões necessárias.

**Importante:** execute os scripts em uma instalação nova. Eles não são migrações para um banco existente; executá-los novamente pode gerar erros relacionados a bancos, tabelas ou missões já existentes.

## 4. Configurar o backend

Abra um terminal na pasta principal do projeto e entre na pasta `backend`:

```powershell
cd backend
```

Instale as dependências:

```powershell
dart pub get
```

Crie um arquivo `.env` dentro da pasta `backend`, utilizando o arquivo `.env.example` como referência.

Preencha as configurações de conexão com o MySQL de acordo com seu ambiente local:

```dotenv
DB_HOST=localhost
DB_PORT=3306
DB_USER=SEU_USUARIO_MYSQL
DB_PASSWORD=SUA_SENHA_MYSQL
DB_NAME=finquest_BD
PORT=3000
CORS_ALLOWED_ORIGINS=http://localhost:59107,http://127.0.0.1:59107
```

Substitua os valores de usuário e senha pelas credenciais locais do MySQL. A variável `DB_PASSWORD` deve estar configurada.

A variável `CORS_ALLOWED_ORIGINS` permite que o Flutter Web se comunique com o backend. As origens acima correspondem à porta `59107`, utilizada na etapa 6, e devem ser informadas sem barra final.

Reinicie o backend caso altere essa configuração depois de iniciar o servidor.

**Importante:** o arquivo `.env` contém configurações locais e não deve ser publicado no GitHub. Variáveis de ambiente definidas no terminal têm prioridade sobre os valores desse arquivo.

## 5. Iniciar o servidor

Ainda na pasta `backend`, execute:

```powershell
dart run bin/servidor.dart
```

Com `PORT=3000`, o backend deverá estar disponível em:

```text
http://localhost:3000
```

Para verificar o funcionamento do servidor e a conexão com o banco de dados, abra no navegador:

http://localhost:3000/health

Quando o banco estiver acessível, a resposta deverá indicar `status: "ok"` e `database: "connected"`.

Se o banco estiver indisponível, a rota retorna HTTP 503.

**Mantenha esse terminal aberto enquanto utiliza o aplicativo.**

## 6. Executar o Flutter Web

Abra um segundo terminal na pasta principal do FinQuest, onde está o arquivo `pubspec.yaml`.

Instale as dependências:

```powershell
flutter pub get
```

Execute o aplicativo no Microsoft Edge, utilizando a porta permitida no CORS:

```powershell
flutter run -d edge --web-port=59107
```

O Flutter abrirá o FinQuest no navegador.

A URL padrão da API no Flutter Web é:

```text
http://localhost:3000
```

Caso seja necessário alterar a URL da API, informe o novo endereço durante a execução. Por exemplo:

```powershell
flutter run -d edge --web-port=59107 --dart-define=FINQUEST_API_URL=http://localhost:3001
```

Nesse exemplo, configure também `PORT=3001` no backend.

Se mudar o endereço ou a porta do Flutter Web, ajuste `CORS_ALLOWED_ORIGINS` para incluir a origem exata exibida no navegador.

**Mantenha os dois terminais e o MySQL em execução**, pois o aplicativo depende deles para realizar cadastro, login, operações do Cofrinho e missões.

---

**Plataforma principal de execução:** Flutter Web no Microsoft Edge.

**Ambiente:** Windows, Dart/Shelf e MySQL.
