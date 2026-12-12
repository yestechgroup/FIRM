# Health check smoke test. Run with: hurl --variable base_url=http://localhost:3000 hurl/health.hurl
GET {{base_url}}/health
HTTP 200
[Asserts]
jsonpath "$.status" == "ok"
