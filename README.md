# FinQuest
**Integrantes:**

- Bruno Barreto Lopes / RGM: 11251100297
- João Victor Alves Saraiva / RGM: 11251101432
- Vinicius Khouri Salmeron / RGM: 11251100301

### Sobre o FinQuest

O **FinQuest** é um aplicativo de educação financeira desenvolvido para ajudar os usuários a organizar suas economias e aprender conceitos básicos sobre o uso do dinheiro de forma simples e interativa.

O aplicativo permite criar metas financeiras, acompanhar o dinheiro guardado por meio do Cofrinho e visualizar o histórico de movimentações.

Além disso, o FinQuest oferece missões educativas sobre organização financeira, como identificação de entradas e saídas, cálculo do saldo mensal e diferenciação entre desejos e necessidades. Ao concluir as missões, o usuário recebe pontos de experiência (XP), tornando o aprendizado mais dinâmico.

O objetivo do FinQuest é incentivar o planejamento financeiro e a criação de hábitos de economia por meio da tecnologia.

## Tecnologias utilizadas

- **Flutter:** desenvolvimento da interface do aplicativo.
- **Dart:** linguagem utilizada no frontend e no backend.
- **FlutterFlow:** ferramenta utilizada na criação da interface.
- **Shelf:** biblioteca Dart utilizada para construir o servidor e as rotas da API.
- **MySQL:** banco de dados utilizado para armazenar usuários, metas, movimentações e progresso nas missões.
- **SQL:** linguagem utilizada nas operações do banco de dados.
- **Visual Studio Code:** ambiente utilizado para trabalhar com o projeto.
- **Microsoft Edge:** navegador utilizado para executar o Flutter Web.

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

## 3. Configurar o banco de dados

Inicie o MySQL e execute os scripts SQL disponíveis na pasta `database`, nesta ordem:

1. `database/finquest_db.sql` — cria a estrutura do banco `finquest_BD`.
2. `database/finquest_dados_iniciais.sql` — cadastra as três missões iniciais.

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

**Ambiente:** VS Code, Dart/Shelf e MySQL.

### Como acessar e testar o FinQuest

Após iniciar o backend e executar o Flutter Web, o aplicativo será aberto no Microsoft Edge.

Para visualizar o aplicativo no formato de celular:

1. No Microsoft Edge, pressione **F12** para abrir as Ferramentas do Desenvolvedor.
2. Ative o modo de exibição em dispositivo móvel clicando no ícone de celular e tablet ou pressionando **Ctrl + Shift + M**.
3. Na barra de dispositivos, selecione um modelo de celular.
4. Se necessário, atualize a página para ajustar a visualização.

Para acessar o FinQuest pela primeira vez:

1. Na tela inicial, clique em **Criar conta**.
2. Preencha os dados solicitados e cadastre um usuário de teste.
3. Entre no aplicativo utilizando o e-mail e a senha cadastrados.
4. Na página inicial, explore as funcionalidades disponíveis.

**Sugestão de dados para teste:**

- **Nome:** Professor Teste
- **E-mail:** [professor.teste@exemplo.com](mailto:professor.teste@exemplo.com)
- **Senha:** Teste@12345

Esses dados são apenas uma sugestão. A conta não está previamente cadastrada e precisa ser criada pelo professor no próprio aplicativo.

## Telas do aplicativo

### Visão geral

![Visão geral das telas do FinQuest](FotosTelas/FinQuest_Visao_Geral.png)

### Boas-vindas

![Tela de boas-vindas](FotosTelas/FinQuest_01_Boas_vindas.png)

### Criar conta

![Tela de criação de conta](FotosTelas/FinQuest_02_Criar_conta.png)

### Login

![Tela de login](FotosTelas/FinQuest_03_Login.png)

### Início

![Tela inicial](FotosTelas/FinQuest_04_Inicio.png)

### Missões

![Tela de missões](FotosTelas/FinQuest_05_Missoes.png)

### Lição: Entradas e saídas

![Lição sobre entradas e saídas](FotosTelas/FinQuest_06_Licao_Entradas_e_saidas.png)

![Continuação da lição sobre entradas e saídas](FotosTelas/FinQuest_06_Licao_Entradas_e_saidas_parte_2.png)

### Desafio: Entradas e saídas

![Desafio sobre entradas e saídas](FotosTelas/FinQuest_07_Desafio_Entradas_e_saidas.png)

### Missão concluída

![Tela de missão concluída](FotosTelas/FinQuest_08_Missao_concluida.png)

### Cofrinho

![Tela do Cofrinho](FotosTelas/FinQuest_09_Cofrinho.png)

![Continuação da tela do Cofrinho](FotosTelas/FinQuest_09_Cofrinho_parte_2.png)

### Criar meta

![Tela de criação de meta](FotosTelas/FinQuest_10_Criar_meta.png)

![Continuação da tela de criação de meta](FotosTelas/FinQuest_10_Criar_meta_parte_2.png)

### Detalhes da meta

![Tela de detalhes da meta](FotosTelas/FinQuest_11_Detalhes_da_meta.png)

![Continuação da tela de detalhes da meta](FotosTelas/FinQuest_11_Detalhes_da_meta_parte_2.png)

### Perfil

![Tela de perfil](FotosTelas/FinQuest_12_Perfil.png)

![Continuação da tela de perfil](FotosTelas/FinQuest_12_Perfil_parte_2.png)

### Lição: Saldo do mês

![Lição sobre o saldo do mês](FotosTelas/FinQuest_13_Licao_Saldo_do_mes.png)

### Desafio: Saldo do mês

![Desafio sobre o saldo do mês](FotosTelas/FinQuest_14_Desafio_Saldo_do_mes.png)

### Lição: Desejos e necessidades

![Lição sobre desejos e necessidades](FotosTelas/FinQuest_15_Licao_Desejos_e_necessidades.png)

![Continuação da lição sobre desejos e necessidades](FotosTelas/FinQuest_15_Licao_Desejos_e_necessidades_parte_2.png)

### Desafio: Desejos e necessidades

![Desafio sobre desejos e necessidades](FotosTelas/FinQuest_16_Desafio_Desejos_e_necessidades.png)

### Meta criada

![Tela de meta criada](FotosTelas/FinQuest_17_Meta_criada.png)

### Validação da meta

![Tela de validação da meta](FotosTelas/FinQuest_18_Validacao_da_meta.png)

### Economia adicionada

![Tela de economia adicionada](FotosTelas/FinQuest_19_Economia_adicionada.png)

### Excluir meta

![Tela de exclusão de meta](FotosTelas/FinQuest_20_Excluir_meta.png)

### Valor inválido

![Tela de valor inválido](FotosTelas/FinQuest_21_Valor_invalido.png)
