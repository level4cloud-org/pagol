import yaml, os, json, io, hashlib, base64

APIS_CONFIG_FILE_PATH = '../apis.yaml' 
APIS_SUPPORTED_TYPES  = ['http', 'edge', 'private', 'regional']

workspace = os.environ['WORKSPACE']

with open(APIS_CONFIG_FILE_PATH, 'r') as f:
    config_file = yaml.safe_load(f)

apis = config_file[workspace]['apis']
print(apis)
# Se tiver apis no arquivo 
if apis:
    current_hashes = {}
    apis_with_no_changes = []

    for api in apis:
        api_type = apis[api]['type'].lower()

        # Verificações
        if api_type not in APIS_SUPPORTED_TYPES:
            raise TypeError(f"API type '{api_type}' not supported. Supported types are {APIS_SUPPORTED_TYPES}")

        if api_type == 'private':
            if apis[api]['custom_domain'] != '':
                raise Exception(f'Private APIs do not support custom domain')

            if apis[api]['vpc_endpoints'] == []:
                raise Exception(f'Private APIs need at least one VPC Endpoint')

        if api_type == 'http' and apis[api]['waf'] != '':
            raise Exception(f'HTTP APIs do not support WAF')
        

        api_file_path = apis[api]['file']
        
        # Muda valor das variáveis
        with io.open(f'../{api_file_path}', 'r', encoding='utf-8-sig') as f:
            api_file = yaml.safe_load(f)
            api_file_string = json.dumps(api_file)

            if config_file[workspace]['variables'] != []:

                for key, value in config_file[workspace]['variables'].items():
                    api_file_string = api_file_string.replace(key, value)
                    
            apis[api]['file'] = json.loads(api_file_string)

        api_string_encoded = json.dumps(apis[api]).encode()

        hash = hashlib.md5(api_string_encoded).hexdigest()

        apis[api]['hash'] = hash

        current_hashes[api] = hash

        # Altera o state se necessário
        # with open(f'../states/{workspace}-state.json', 'w') as f:
        #     json.dump(current_hashes, f, indent=2)
    try:
        # Pega as hashes dos arquivos e compara com as novas
        with open(f'../states/{workspace}-state.json', 'r') as f:
            old_hashes = json.load(f)

        for k in current_hashes:
            try:
                if old_hashes[k] == current_hashes[k]:
                    apis_with_no_changes.append(k)
                    del apis[k]
                else:
                    pass
            except KeyError:
                pass
    except:
        pass

    config_file[workspace]['workspace'] = workspace
    config_file[workspace]['apis'] = apis
    config_file[workspace]['apis_with_no_changes'] = apis_with_no_changes

    with open('payload.json', 'w') as f:
        json.dump(config_file[workspace], f)