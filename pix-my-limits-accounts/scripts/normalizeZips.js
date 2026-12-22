/* eslint-disable @typescript-eslint/no-var-requires */
const fs = require('fs');
const execSync = require('child_process').execSync;

const SERVELESS_PATH = '.serverless';
const HOOK_NAME = '[after:package:createDeploymentArtifacts hook]';

function message(msg) {
  console.log(`${HOOK_NAME}: ${msg}`);
}

function getFilesZip() {
  message(`Buscando os Zips na pasta : ${SERVELESS_PATH}`);
  let files = fs.readdirSync(SERVELESS_PATH);
  files = files.filter((item) => {
    item = item.toLowerCase();
    return item.lastIndexOf('.zip') !== -1 && item.includes('layer') === false;
  });
  return files;
}

function normalizeZip(file) {
  if (execSync) {
    message(`Normalizando o ZIP : ${file}`);
    file = file.replace('.zip', '');
    // Extrai o ZIP
    result = execSync(
      `cd ${SERVELESS_PATH} && unzip -qq ${file}.zip -d ${file}`
    )
      .toString()
      .trim();

    // Remove o node Modules
    result = execSync(`cd ${SERVELESS_PATH} && rm -rf ${file}/node_modules`)
      .toString()
      .trim();

    // Zipa a pasta
    result = execSync(
      `cd ${SERVELESS_PATH}/${file}/ && zip -q -FSr ../${file}.zip .`
    )
      .toString()
      .trim();

    // Apaga a pasta
    result = execSync(`rm -rf ${SERVELESS_PATH}/${file}/`).toString().trim();
    message(`Zip ${file} normalizado com sucesso`);
  }
}

async function main() {
  message('Removendo Dependências dos .zip');
  let files = getFilesZip();
  if (files && files.length > 0) {
    files.forEach((file) => {
      normalizeZip(file);
    });
  }
}

main();
