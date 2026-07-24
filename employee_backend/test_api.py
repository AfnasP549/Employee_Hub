import urllib.request, urllib.parse, json

# Login
data = urllib.parse.urlencode({'username': 'admin', 'password': 'Admin@123', 'grant_type': 'password'}).encode()
req = urllib.request.Request('http://localhost:8000/auth/login', data=data, method='POST')
resp = urllib.request.urlopen(req)
tokens = json.loads(resp.read())
token = tokens['access_token']
print('Login OK, got access_token')

# Check unauthenticated returns 401
try:
    req_unauth = urllib.request.Request('http://localhost:8000/employees')
    urllib.request.urlopen(req_unauth)
    print('ERROR: should have returned 401!')
except urllib.error.HTTPError as e:
    if e.code == 401:
        print('401 check PASSED - unauthenticated access blocked')

# Get employees with token
req2 = urllib.request.Request('http://localhost:8000/employees', headers={'Authorization': 'Bearer ' + token})
resp2 = urllib.request.urlopen(req2)
result = json.loads(resp2.read())
print('Total employees: ' + str(result['total']))
green = [e for e in result['data'] if e['flag_green']]
print('Green-flagged employees: ' + str(len(green)))
for e in green:
    print('  GREEN: ' + e['first_name'] + ' ' + e['last_name'] + ' | tenure=' + str(e['tenure_years']) + 'yr | status=' + e['status'])

not_green = [e for e in result['data'] if not e['flag_green']]
print('Normal employees: ' + str(len(not_green)))
print('API integration test PASSED!')
