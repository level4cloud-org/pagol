// eslint-disable-next-line @typescript-eslint/no-var-requires
const { InvokeCommand, LambdaClient } = require('@aws-sdk/client-lambda');

const runAuthProxyFn = async (functionName, event) => {
  const input = {
    FunctionName: functionName,
    InvocationType: 'RequestResponse',
    Payload: Buffer.from(JSON.stringify(event), 'utf8'),
  };
  const command = new InvokeCommand(input);
  const client = new LambdaClient();
  const result = await client.send(command);
  if (result.StatusCode === 200) {
    const data = JSON.parse(Buffer.from(result.Payload).toString());
    if (data.context.paymentAccountId === null) {
      data.context.paymentAccountId = '';
    }
    return data;
  }

  throw Error('Authorizer error');
};

const mylocalBackofficeAuthProxyFn = async (event) => {
  return runAuthProxyFn('custom-authorizer-dev-backofficeAuthorizer', event);
};

const mylocalAppAuthProxyFn = async (event) => {
  return runAuthProxyFn('custom-authorizer-dev-authenticate', event);
};

module.exports = { mylocalAppAuthProxyFn, mylocalBackofficeAuthProxyFn };
