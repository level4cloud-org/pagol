| Statements | Branches | Functions | Lines |
| --- | --- | --- | --- |
| ![Statements](https://img.shields.io/badge/statements-0.2%25-red.svg?style=flat) | ![Branches](https://img.shields.io/badge/branches-1.35%25-red.svg?style=flat) | ![Functions](https://img.shields.io/badge/functions-1.35%25-red.svg?style=flat) | ![Lines](https://img.shields.io/badge/lines-0.2%25-red.svg?style=flat) |

<h1 align="center">
    Pix My Limits
</h1>

<h4 align="center">
	Serviço de notificação para o módulo pix indireto
</h4>

## Sobre o projeto

O projeto tem o principal objetivo de realizar realizar as notificações que forem pertinentes ao pix como por exemplo: SMS, Email e etc.

## Funcionamento

<img src="assets/infra.png" alt=""/>

<br>

## Pré-requisitos

Antes de começar, você vai precisar ter instalado em sua máquina a seguinte ferramenta: Node.js. Além disto é bom ter um editor para trabalhar com o código como VSCode. Também é necessário possuir o docker-compose instalado e a ferramenta AWS CLI.

## Rodando o Projeto Localmente

Utilizando o Local Stack

```bash

# Instale as dependências
$ npm install

# Na pasta raiz do projeto
$ docker-compose up

# Faça o deploy para o localstack
$ npm run deploy-localstack

# Configure seu perfil do AWS CLI, preencha o Secret e o ID com o valor 'test'
$ aws configure --profile localstack

# Envie uma mensagem para a fila
$ aws sqs send-message --endpoint-url http://localhost:4566 --queue-url http://localhost:4566/000000000000/PIX_NOTIFICATIONS_QUEUE --message-body "Mensagem de Teste" --profile localstack

```

Sem utilizar o Local Stack

```bash
# Instale as dependências
$ npm install

# Para executar a lambda utilize comando
$ npm run invoke:sqs:local -- NOME_DA_LAMBDA CAMINHO_DO_MOCK

# Como por exemplo
$ npm run invoke:sqs:local -- handleQueueMessage mocks/sqs-event-trigger.json
```

## Variáveis de ambiente

Nos projetos serverless poderemos ter 2 tipos de variáveis de ambiente:

- As variáveis de ambiente definidas por arquivos .env.
- As variáveis de ambiente que virão do Secrets Manager.

O critério principal para utilizar uma ou outra é sobre a confidencialidade do dado.

<b><p style="color:red"> NÃO COLOQUE DADOS SENSÍVEIS EM ARQUIVOS .ENV </p></b>

Para utilizar uma variável de ambiente via arquivo .env basta criar um arquivo .env.[STAGE] para o ambiente que for utilizado:

| Arquivo    | Descrição                                            |
| ---------- | ---------------------------------------------------- |
| .env.local | Variável de ambiente para rodar localmente.          |
| .env.ci    | Variável de ambiente para utilizar no CI.            |
| .env.dev   | Variável de ambiente do ambiente de desenvolvimento. |
| .env.hml   | Variável de ambiente do ambiente de homologação.     |
| .env.prd   | Variável de ambiente do ambiente de produção.        |

Para utilizar uma variável de ambiente via Secrets Manager é necessário seguir os seguintes passos:

1. Criar as variáveis no Secrets Manager. `[Seguir o padrão definido por arquitetura]`
2. Criar variáveis no projeto com o sufixo \_SECRETS_MANAGER.
3. Todo início de lambda chamar o método `initializeEnvs()`.
4. Acessar as variáveis via `process.env.` conforme foram cadastradas no Secrets Manager.
