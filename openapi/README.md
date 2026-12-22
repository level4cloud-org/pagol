# APIs Open-API

#### Sumário
- [APIs Open-API](#apis-open-api)
      - [Sumário](#sumário)
  - [Conteúdo do repositório](#conteúdo-do-repositório)
  - [Como usar?](#como-usar)
    - [Criando uma API](#criando-uma-api)
    - [Alterando uma API](#alterando-uma-api)
    - [Removendo uma API](#removendo-uma-api)
  - [Integrações](#integrações)
    - [Lambda](#lambda)
    - [HTTP (Proxy)](#http-proxy)
    - [Event Hub](#event-hub)
    - [Integraçao Privada (VPC Link)](#integraçao-privada-vpc-link)


## Conteúdo do repositório

Este repositório é composto pelos seguintes itens:

- Pasta `files/`: armazena arquivos *.json* das APIs;

- Arquivo `apis.yaml`: possui as especificações das APIs que devem ser criadas em cada workspace;

- Arquivo `generate-payload.sh`: script que analisa o arquivo `apis.yaml` e gera o payload para a requisição que será realizada.

O pipeline desse repositório é responsável por criar APIs em diferentes contas da organização Pagol através de arquivos com especificações OpenAPI. **Cada arquivo é considerado uma API diferente.**

A leitura da documentação das extensões ofertadas pela AWS para arquivos Open API é de suma importância para garantir a correta sintaxe dos arquivos json e o efeito desejado na criação da API. [Clique aqui](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions.html) para acessar a documentação.

NOTA¹: Fique atento ao tipo de API escolhida!! HTTP Apis suportam somente integrações do tipo HTTP (Proxy) e com Lambda, enquanto REST APIs (edge, private ou regional) suportam todas as integrações exemplificadas.
NOTA²: Os exemplos de integrações para HTTP APIs na pasta `files/examples` estão com o prefixo 'httpApi', enquanto os exemplos para REST APIs não possuem prefixo.
NOTA³: REST APIs suportam especificações OpenAPI nas versões 2.0 e 3.0. Para HTTP APIs, apenas a versão 3.0 é suportada.

## Como usar?
### Criando uma API
Para criar uma API, você deve:
1. Salvar o arquivo *.json* com especificações da API na pasta `files/` (ou outra pasta, caso desejado).
<br>
2. Selecionar o respectivo workspace, conta e região em que deve ficar a API no arquivo `apis.yaml`. Em seguida, escolha o tipo de endpoint (*private*, *edge* ou *regional*) desejado para a API e insira, no formato de lista, o caminho do arquivo *.json* da respectiva API. 

Exemplo de configuração no arquivo `apis.yaml`:
```
apps-nonprod-us-east-1:
    account_id: 136587780966
    region: us-east-1
    apis:
        private: 
            - files/private-api.json
        edge: 
            - files/event-hub-integration.json
        regional: []
```

3. Commitar no repositório para que o pipeline faça os procedimentos para a criação das APIs.
<br>
4. Verificar o *plan* no pipeline. 
	<br>
    > No BitBucket, na aba esquerda do repositório, vá em *Pipelines*, procure pelo *plan* do workspace desejado e visualize as alterações que serão feitas clicando no passo `jq . plan-output-$WORKSPACE.json` na tela de *Build* do pipeline.

5. Aplique as mudanças no *apply*.
    <br>
    > Caso as mudanças estejam corretas, procure pelo *apply* do workspace desejado e clique em "Run". Visualize a resposta do servidor clicando no passo `jq . response-$WORKSPACE.json` na tela de *Build* do pipeline.

Obs.¹: APIs do tipo *private* não são deployadas automaticamente. É necessário criar uma [política de recursos](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-private-apis.html), adicionar à API e dar deploy. 

### Alterando uma API

Para alterar uma API, você deve:

1. Editar o arquivo *.json* da API com as modificações necessárias.
<br>
2. Commitar no repositório. 
<br>
3. Repetir os passos 4 (*plan*) e 5 (*apply*) de [Criando uma API](#criando-uma-api).

### Removendo uma API

Para remover uma API, você deve:

1. Remover o caminho do arquivo *.json* do respectivo workspace no arquivo `apis.yaml`
<br>
2. Commitar no repositório.
<br>
3. Repetir os passos 4 (*plan*) e 5 (*apply*) de [Criando uma API](#criando-uma-api).

## Integrações
Essa seção mostra como especificar integrações para os métodos da API no arquivo OpenAPI. 

A AWS oferece [extensões do API Gateway para OpenAPI](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions.html). Maiores detalhes sobre a integração utilizada (bem como customização de *responses*, *requestTemplates*, *responseTemplates*, etc.) podem ser encontrados [aqui](https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-integration.html).

### Lambda 
Essa integração permite que um método chame uma função Lambda.

Para usá-la, você deve:
1. Inserir o seguinte trecho da integração no método do caminho selecionado no arquivo *.json* da API:

Para **REST API**:
```
"x-amazon-apigateway-integration" : {
    "type" : "aws",
    "uri" : "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:136587780966:function:teste/invocations",
    "httpMethod" : "POST",
    "credentials" : "arn:aws:iam::136587780966:role/apigateway-invoke-lambda-role",
    "passthroughBehavior": "when_no_templates",
    "responses" : {
        "default" : {
            "statusCode": "200",
            "responseTemplates": {
                "application/json": ""
            }
        }
    }
}
```
Para **HTTP API**:
```
"x-amazon-apigateway-integration": {
    "type": "aws_proxy",
    "httpMethod": "POST",
    "uri": "arn:aws:lambda:us-east-1:136587780966:function:teste",
    "credentials" : "arn:aws:iam::136587780966:role/apigateway-invoke-lambda-role",
    "payloadFormatVersion": "1.0"
}
```
2. Fazer as alterações (caso necessário) nos seguintes campos:
    - **uri**
        > É a URL para onde enviar a requisição. 

        Para **REST API**: Como se trata de uma Lambda, **deve** seguir o formato `arn:aws:apigateway:<api-region>:lambda:path/2015-03-31/functions/<function-arn>/invocations`, em que `<api-region>` é a região onde está a API e `<function-arn>` é o ARN da função a ser invocada.

        Para **HTTP API**: É o ARN da função. O formato é `arn:aws:lambda:<lambda-region>:<account-id>:function:<lambda-name>`.
    
    - **credentials** 
        > É o ARN da role que permite que a API invoque a função Lambda. 
        Em todas as contas da Pagol foi criada a role *apigateway-invoke-lambda-role*. Portanto, basta inserir o ID da conta no lugar de `<account>` em `arn:aws:iam::<account>:role/apigateway-invoke-lambda-role`.

    - **payloadFormat** (somente para HTTP API)
        > Especifica a versão do formato de payload que o API Gateway enviará para a Labda. Valores suportados são "1.0" e "2.0". Caso nenhum valor seja especificado, a última versão é adotada por padrão.

Obs.¹: o método no campo **httpMethod** para a integração com Lambda deve ser sempre POST.
Obs.²: é possível customizar o campo **responses** e seus sub-campos. 

### HTTP (Proxy)
Essa integração serve como um proxy, redirecionando a requisição para outro endpoint.

Para usá-la, você deve:
1. Inserir o seguinte trecho da integração no método do caminho selecionado no arquivo *.json* da API:


Para **REST API**:
```
"x-amazon-apigateway-integration": {
    "uri": "https://loyalty-app.hml.apps.pagol.com.br/",
    "httpMethod": "GET",
    "type": "http_proxy",
    "responses": {
        "default": {
            "statusCode": "200",
            "responseTemplates": {
                "application/json": ""
            }
        }
    }
}
```

Para **HTTP API**:
```
"x-amazon-apigateway-integration": {
    "type": "http_proxy",
    "httpMethod": "GET",
    "uri": "http://petstore.execute-api.us-west-1.amazonaws.com/petstore/pets/{petId}",
    "payloadFormatVersion": "1.0"
}
```

2. Fazer as alterações (caso necessário) nos seguintes campos:
    - **uri** 
        > É a URL para onde deve ser redirecionada a requisição.
    - **httpMethod** 
        > Método HTTP para a requisição. 
    - **payloadFormat** (somente para HTTP API)
        > Especifica a versão do formato de payload que o API Gateway enviará para a Labda. Valores suportados são "1.0" e "2.0". Caso nenhum valor seja especificado, a última versão é adotada por padrão.

Obs.¹: é possível customizar o campo **responses** e seus sub-campos.

### Event Hub
Essa integração permite o envio de eventos para o event hub da conta shared-services, os quais são enviado para o SNS e em seguida para as filas (SQS) das demais contas.

Para usá-la, você deve:
1. Inserir o seguinte trecho da integração no método do caminho selecionado no arquivo *.json* da API:

```
"x-amazon-apigateway-integration": {
    "credentials": "arn:aws:iam::355430234621:role/service-role/event-bridge-to-hub-bus",
    "responses": {
        "default": {
            "statusCode": "200",
            "responseTemplates": {
                "application/json": "set($inputRoot = $input.path('$'))"
            }
        }
    },
    "requestTemplates": {
        "application/json": 
            "#set($context.requestOverride.header.X-Amz-Target = \"AWSEvents.PutEvents\") \n#set($context.requestOverride.header.Content-Type = \"application/x-amz-json-1.1\") \n#set($data = $input.json('$')) \n{\n\"Entries\": [ \n     {\n\"Detail\": \"$util.escapeJavaScript($data).replaceAll(\"\\'\", \"'\")\", \n \"DetailType\": \"hub-integration-sample\", \n \"EventBusName\": \"default\", \n \"Source\": \"pagol.operations\" \n} \n] \n}" 
    },
    "uri": "arn:aws:apigateway:us-east-1:events:action/PutEvents",
    "passthroughBehavior": "when_no_templates",
    "httpMethod": "POST",
    "type": "aws"
}
```

2. Fazer as alterações (caso necessário) nos seguintes campos:
    - **credentials** 
        > É o ARN da role que permite que a API envie eventos para o event hub. 
        **Para contas diferentes da shared-services**, o valor deve ser `arn:aws:iam::<account>:role/service-role/event-bridge-to-hub-bus`, em que `<account>` é o ID da conta. 
        **Para a conta shared-services**, o valor deve ser `arn:aws:iam::839318532592:role/api-gw-eventbridge-default-hub-role`.
    - **DetailType**
        > Informa os detalhes da operação para ser enviado no evento. 
        É localizado no campo **requestTemplates** -> **application/json** -> **DetailType**. 
        Para um evento de compra de pontos, por exemplo, o valor pode ser *points-purchased*. 
        
Obs.¹: é possível customizar o campo **responses** e seus sub-campos.
Obs.²: o campo **requestTemplates** NÃO deve ser alterado, com exceção do **DetailType**.
Obs.³: os campos **uri** e **httpMethod** também NÃO devem ser alterados.

### Integraçao Privada (VPC Link)
A integração privada do API Gateway permite a exposição de seus recursos HTTP/HTTPS em uma Amazon VPC para acesso de clientes fora da VPC. 

Para usá-la, você deve:
1. Inserir o seguinte trecho da integração no método do caminho selecionado no arquivo *.json* da API:

```
"x-amazon-apigateway-integration": {
    "responses": {
        "default": {
        "statusCode": "200"
        }
    },
    "uri": "http://myApi.example.com",
    "passthroughBehavior": "when_no_match",
    "connectionType": "VPC_LINK",
    "connectionId": "f2x4pc",
    "httpMethod": "GET",
    "type": "http_proxy"
}
```

2. Fazer as alterações (caso necessário) nos seguintes campos:
    - **uri**
        > URL do recurso na Amazon VPC.

        Obs: a conta **apps-nonprod** possui 2 clusters, que são *hml-apps* e *hml-credito*. Sendo assim, é necessário especificar a porta na URL para os recursos do cluster de crédito (*ecs-credito-hml*).
        
        Exemplos de URL para recursos do cluster *hml-apps*:
        - https://loyalty-app.hml.apps.pagol.com.br
        - https://loyalty-backoffice.hml.apps.pagol.com.br
        - https://qatools.hml.apps.pagol.com.br

        Exemplos de URL para recursos do cluster *hml-credito*:
        - https://loan-bff.hml.apps.pagol.com.br:8443
        - https://loan-dc.hml.apps.pagol.com.br:8443
        
    - **connectionId**
        > ID de um VpcLink.

        Tabela de IDs por conta e tipo de API (REST/HTTP):
        
        | **Conta**        | **VPC Link ID**           |
        |------------------|---------------------------|
        | apps-nonprod     | REST: 6nwqlp <br> HTTP: 4a6o4s |
        | bankeiro-nonprod | REST: tfom4j <br> HTTP: tjkjlq |
        | services         | REST: m9akug <br> HTTP: vy8pmo |
        | bankeiro-prod    | REST: 0xu16f <br> HTTP: a81k4m |
        | apps-prod        | REST: a2gdiy <br> HTTP:        |

    - **httpMethod**
        > Método HTTP para a requisição. 

Obs.¹: é possível customizar o campo **responses** e seus sub-campos.

Exemplos de utilização podem ser encontrados nos arquivos *.json* da pasta `files/examples`.

## *Export Workspace*

1. shared-services:         `export WORKSPACE=shared-services-us-east-1`
2. apps-dev:                `export WORKSPACE=apps-dev-us-east-1`
3. apps-nonprod:            `export WORKSPACE=apps-nonprod-us-east-1`
4. apps-prod:               `export WORKSPACE=apps-prod-us-east-1`
5. bankeiro-dev:            `export WORKSPACE=bankeiro-dev-us-east-1`
6. bankeiro-nonprod:        `export WORKSPACE=bankeiro-nonprod-us-east-1`
7. bankeiro-prod:           `export WORKSPACE=bankeiro-prod-us-east-1`
8. matera-nonprod:          `export WORKSPACE=matera-nonprod-us-east-1`
9. matera-prod:             `export WORKSPACE=matera-prod-us-east-1`
10. funcao-nonprod:         `export WORKSPACE=funcao-nonprod-us-east-1`
11. funcao-prod:            `export WORKSPACE=funcao-prod-us-east-1`
12. antecipacao-dev:        `export WORKSPACE=antecipacao-dev-us-east-1`
13. antecipacao-nonprod:    `export WORKSPACE=antecipacao-nonprod-us-east-1`
14. antecipacao-prod:       `export WORKSPACE=antecipacao-prod-us-east-1`