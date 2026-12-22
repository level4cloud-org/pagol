/* eslint-disable @typescript-eslint/no-var-requires */
const axios = require('axios');
const fs = require('fs');
const process = require('process');
const { execSync } = require('child_process');
require('dotenv').config();
const sourceUrl = 'https://pagol-falcao.s3.amazonaws.com/layerLibsPagol/';
async function downloadJSON(url, version) {
  try {
    console.log(`Recuperando Layer versão : ${version}`);
    let newUrl = `${url}version_${version}.json`;
    console.log(`Url : ${newUrl}`);
    const response = await axios.get(newUrl);
    return response.data;
  } catch (error) {
    console.error('Error downloading JSON:', error.message);
    return null;
  }
}
async function openPackage() {
  try {
    const response = fs.readFileSync('package.json', 'utf8');
    if (response) {
      return JSON.parse(response);
    }
    return null;
  } catch (error) {
    console.error('Error downloading JSON:', error.message);
    return null;
  }
}
async function main() {
  if (process.env.LAYER_PAGOL_COMMONS_VERSION === undefined) {
    throw new Error('Variável LAYER_PAGOL_COMMONS_VERSION não encontrada');
  }
  try {
    console.log(
      'Caso não esteja na VPN, não será possível trazer as LIB da @pagol'
    );
    const layerVersion = process.env.LAYER_PAGOL_COMMONS_VERSION;
    const packageRemoteLayer = await downloadJSON(sourceUrl, layerVersion);
    console.log(packageRemoteLayer);
    const packageLocal = await openPackage();
    let isDiffLibs = false;
    if (packageRemoteLayer !== null && packageLocal !== null) {
      if (packageLocal.devDependencies === undefined) {
        packageLocal.devDependencies = {};
      }
      for (const [key, value] of Object.entries(
        packageRemoteLayer.dependencies
      )) {
        if (
          packageLocal.devDependencies[key] === undefined ||
          packageLocal.devDependencies[key] !== value
        ) {
          isDiffLibs = true;
          packageLocal.devDependencies[key] = value;
          console.log(`Incluindo Lib : ${key}: ${value}`);
        }
      }
      if (isDiffLibs === true) {
        const packageLocalStr = JSON.stringify(packageLocal, null, 2);
        fs.writeFileSync('package.json', packageLocalStr, 'utf8');
        console.log('Instalando/Atualizando as Novas Libs via npm install');
        execSync('npm install');
        console.log(
          'Biblotecas Adicionadas, caso não apareçam, basta rodar npm install'
        );
      } else {
        console.log('Sem alterações entre Libs Layer x Libs Projeto');
      }
    } else {
      console.log('Error ao trazer as Libs da Layer para devDependencies');
    }
  } catch (error) {
    console.log(
      `Error ao trazer as Libs da Layer para devDependencies, error ${JSON.stringify(
        error
      )}`
    );
  }
}
main();