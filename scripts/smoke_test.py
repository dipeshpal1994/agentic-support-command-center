import json
import urllib.request

request = urllib.request.Request(
    "http://localhost:8000/v1/cases",
    data=b'{"customer_id":"cust-42","subject":"Refund delayed","description":"Refund has not arrived after 10 days","priority":"high"}',
    headers={"content-type": "application/json", "x-api-key": "local-development-key"},
    method="POST",
)
with urllib.request.urlopen(request, timeout=10) as response:
    body = json.load(response)
assert "case_id" in body, body
print(json.dumps(body, indent=2))
