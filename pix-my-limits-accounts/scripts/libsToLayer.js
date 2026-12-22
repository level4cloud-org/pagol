/* eslint-disable @typescript-eslint/no-var-requires */
const fs = require('fs');

const PATH_PACKAGE_LAYER_NODE_MODULES =
  './lambda-layer-nd/nodejs/node18/package.json';

async function openPackage(path) {
  try {
    const response = fs.readFileSync(path, 'utf8');
    if (response) {
      return JSON.parse(response);
    }
    return null;
  } catch (error) {
    console.error(`Error downloading Open Package: ${path}`, error.message);
    return null;
  }
}

async function main() {
  try {
    const packageProject = await openPackage('package.json');
    const packagelayerNodeModules = await openPackage(
      PATH_PACKAGE_LAYER_NODE_MODULES
    );

    if (packageProject !== null && packagelayerNodeModules !== null) {
      if (packagelayerNodeModules.dependencies === undefined) {
        packagelayerNodeModules.dependencies = {};
      }
      for (const [key, value] of Object.entries(packageProject.dependencies)) {
        packagelayerNodeModules.dependencies[key] = value;
        console.log(`${key}: ${value}`);
      }

      const packagelayerNodeModulesStr = JSON.stringify(
        packagelayerNodeModules,
        null,
        2
      );
      fs.writeFileSync(
        PATH_PACKAGE_LAYER_NODE_MODULES,
        packagelayerNodeModulesStr,
        'utf8'
      );
    } else {
      console.log(
        'Error ao sincronizar as LIBS do Projeto com a Layer Node Modules'
      );
    }
  } catch (error) {
    console.log(
      `Error ao sincronizar as LIBS do Projeto com a Layer Node Modules, error : ${JSON.stringify(
        error
      )}`
    );
  }
}

main();
