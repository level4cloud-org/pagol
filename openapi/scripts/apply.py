import os, requests, json, pprint

WORKSPACE = os.environ['WORKSPACE']
URL       = 'https://openapi-api-main.shared.pagol.com.br/apply'
# URL         = 'https://openapi-api-stg.shared.pagol.com.br/apply'
HEADERS   = {'Content-Type' : 'application/json'}

f = open(f'plan-{WORKSPACE}.json')

PAYLOAD = json.load(f)

response = requests.post(URL, json = PAYLOAD, headers = HEADERS)

response_body = json.loads(response.text)

pprint.pprint(response_body, sort_dicts = False)


hashes = {}

try:    
    apis = response_body['CREATED'] + response_body['UPDATED']

    for api in apis:
        for k, v in api.items():
            hashes[k] = v

    state_file = open(f'../states/{WORKSPACE}-state.json')

    state = json.load(state_file)
    
    for api in response_body['REMOVED']:
        if api in state:
            del state[api]

    for k, v in hashes.items():
        state[k] = v

    with open(f'../states/{WORKSPACE}-state.json', 'w') as f:
        json.dump(state, f, indent=2)

except KeyError:
    pass

except FileNotFoundError:
    with open(f'../states/{WORKSPACE}-state.json', 'w') as f:
        json.dump(hashes, f, indent=2)