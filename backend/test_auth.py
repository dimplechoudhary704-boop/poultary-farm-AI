import json
from urllib.request import Request, urlopen
from urllib.error import HTTPError

base = 'http://127.0.0.1:5000'

for path, payload in [
    ('/signup', {'full_name': 'Test User', 'email': 'testuser@example.com', 'password': 'StrongPass123'}),
    ('/login', {'email': 'testuser@example.com', 'password': 'StrongPass123'})
]:
    req = Request(base + path, data=json.dumps(payload).encode('utf-8'), headers={'Content-Type': 'application/json'})
    try:
        with urlopen(req, timeout=10) as resp:
            print(path, resp.status, resp.read().decode('utf-8'))
    except HTTPError as err:
        print(path, err.code, err.read().decode('utf-8'))
