import os, requests, json, pprint

WORKSPACE = os.environ['WORKSPACE']
URL       = 'https://openapi-api-main.shared.pagol.com.br/plan'
# URL         = 'https://openapi-api-stg.shared.pagol.com.br/plan'
HEADERS   = {'Content-Type' : 'application/json'}

f = open('payload.json')

PAYLOAD = json.load(f)

response = requests.post(URL, json = PAYLOAD, headers = HEADERS)

response_body = json.loads(response.text)

with open(f'plan-{WORKSPACE}.json', 'w') as outfile:
    json.dump(response_body, outfile)

if 'APIS' in response_body:
    del response_body['APIS']

pprint.pprint(response_body, sort_dicts = False)