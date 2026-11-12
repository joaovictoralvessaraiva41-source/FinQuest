# Como executar o FinQuest

Este guia apresenta as etapas necessárias para executar o FinQuest localmente no Windows, utilizando **Flutter Web no Microsoft Edge**, backend em Dart/Shelf e banco de dados MySQL.

## 1. Pré-requisitos

Antes de iniciar, é necessário ter instalado:

- Flutter SDK, com Dart incluído. O backend exige Dart `maior ou igual a 3.13.0` e `menor que 4.0.0`.
- MySQL Server.
- Microsoft Edge.
- Visual Studio Code (VS Code).
- MySQL Workbench ou outra ferramenta para executar os scripts SQL.

O **Git é opcional** e será necessário apenas se você optar por clonar o repositório.

Verifique se o Flutter está configurado corretamente executando no terminal:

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
4. Localize a pasta extraída que contém `pubspec.yaml`, `lib/`, `backend/` e `database/`.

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

### Preparar as dependências pelo VS Code

1. Abra o Visual Studio Code.
2. Clique em **Arquivo → Abrir Pasta**.
3. Selecione a pasta principal do FinQuest, onde está o arquivo `pubspec.yaml`.
4. No menu superior, clique em **Terminal → Novo Terminal**.
5. Confira se o terminal está na pasta principal do projeto.

Instale as dependências do Flutter:

```powershell
flutter pub get
```

Aguarde a conclusão do comando. Depois, instale as dependências do backend:

```powershell
cd backend
dart pub get
cd ..
```

Ao final, o terminal retornará à pasta principal do FinQuest.

**Importante:** na primeira abertura do projeto, o VS Code pode apresentar muitos erros temporários porque as dependências ainda não foram instaladas. Execute `flutter pub get` e aguarde a atualização da análise do Dart antes de avaliar esses problemas.

Se necessário, execute:

```powershell
flutter analyze
```

O projeto pode apresentar avisos e recomendações de estilo provenientes do FlutterFlow. Esses avisos não significam necessariamente que o aplicativo não consiga compilar.

## 3. Configurar o banco de dados

Inicie o MySQL e execute os scripts SQL disponíveis na pasta `database`, nesta ordem:

1. `database/finquest_db.sql` — cria a estrutura do banco `finquest_BD`.
2. `database/finquest_dados_iniciais.sql` — cadastra as três missões iniciais.

Os scripts podem ser executados pelo MySQL Workbench ou outra ferramenta de gerenciamento do MySQL, utilizando um usuário com as permissões necessárias.

**Importante:** execute os scripts em uma instalação nova. Eles não são migrações para um banco existente; executá-los novamente pode gerar erros relacionados a bancos, tabelas ou missões já existentes.

## 4. Configurar o backend

No VS Code, utilize o **Explorador de Arquivos**, localizado na lateral esquerda, para configurar o backend:

1. Localize e expanda a pasta `backend`.
2. Encontre o arquivo `.env.example`, que contém o modelo de configuração.
3. Clique com o botão direito sobre a pasta `backend` e selecione **Novo Arquivo**.
4. Digite `.env` como nome do arquivo e pressione Enter.
5. Abra o novo arquivo `.env` e preencha as configurações abaixo:

```dotenv
DB_HOST=localhost
DB_PORT=3306
DB_USER=SEU_USUARIO_MYSQL
DB_PASSWORD=SUA_SENHA_MYSQL
DB_NAME=finquest_BD
PORT=3000
CORS_ALLOWED_ORIGINS=http://localhost:59107,http://127.0.0.1:59107
```

Substitua `SEU_USUARIO_MYSQL` e `SUA_SENHA_MYSQL` pelas credenciais do MySQL instalado em seu computador.

Pressione **Ctrl + S** para salvar o arquivo.

**Atenção:** os endereços de `CORS_ALLOWED_ORIGINS` devem conter `http://`, com as duas barras `/` depois dos dois-pontos. Não coloque as barras antes de `http` nem acrescente outra barra depois do número da porta.

Essas origens correspondem à porta `59107`, utilizada na execução do Flutter Web.

**Importante:** o arquivo `.env` contém configurações locais e não deve ser publicado no GitHub. Variáveis de ambiente definidas no terminal têm prioridade sobre os valores desse arquivo.

## 5. Iniciar o servidor

No VS Code, abra um terminal pelo menu **Terminal → Novo Terminal**.

Se o terminal estiver na pasta principal do FinQuest, entre na pasta `backend`:

```powershell
cd backend
```

Inicie o servidor:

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

No VS Code, abra um segundo terminal clicando em **Terminal → Novo Terminal**.

Confira se esse terminal está na pasta principal do FinQuest, onde está o arquivo `pubspec.yaml`.

Se estiver na pasta `backend`, retorne à pasta principal:

```powershell
cd ..
```

Execute o aplicativo no Microsoft Edge:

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

**Ambiente:** Windows, VS Code, Dart/Shelf e MySQL.
