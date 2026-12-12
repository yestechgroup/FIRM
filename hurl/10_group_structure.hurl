# Example group structure (#20, #3 §4.1), round-tripped through the
# generated API. Vars: base_url, api_key.
#
#   Atlas Holdings plc (GB)
#   ├── 100%  Atlas Operations Ltd (GB)
#   └──  60%  Atlas Energy BV (NL) ── 40%  Northwind Infrastructure Fund (LU)
#
# Roles are not stored: Atlas Holdings is "the parent" only because it holds
# Ownership edges, and Atlas Energy has two shareholders.

# --- Entities ---------------------------------------------------------------

POST {{base_url}}/api/v1/structure/legal-entity
Authorization: Bearer {{api_key}}
{
  "name": "Atlas Holdings plc",
  "kind": "company",
  "jurisdiction": "GB",
  "lei": "213800ABCDEFGHIJKL12",
  "registration_number": "01234567"
}

HTTP 201
[Captures]
holdco_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/structure/legal-entity
Authorization: Bearer {{api_key}}
{
  "name": "Atlas Operations Ltd",
  "kind": "company",
  "jurisdiction": "GB"
}

HTTP 201
[Captures]
opco_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/structure/legal-entity
Authorization: Bearer {{api_key}}
{
  "name": "Atlas Energy BV",
  "kind": "company",
  "jurisdiction": "NL"
}

HTTP 201
[Captures]
energy_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/structure/legal-entity
Authorization: Bearer {{api_key}}
{
  "name": "Northwind Infrastructure Fund",
  "kind": "fund",
  "jurisdiction": "LU"
}

HTTP 201
[Captures]
fund_id: jsonpath "$.data.id"

# --- Ownership edges --------------------------------------------------------

POST {{base_url}}/api/v1/structure/ownership
Authorization: Bearer {{api_key}}
{
  "parent_id": "{{holdco_id}}",
  "subsidiary_id": "{{opco_id}}",
  "percentage": 100,
  "effective_from": "2020-01-01"
}

HTTP 201
[Captures]
own_opco_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/structure/ownership
Authorization: Bearer {{api_key}}
{
  "parent_id": "{{holdco_id}}",
  "subsidiary_id": "{{energy_id}}",
  "percentage": 60,
  "effective_from": "2022-07-01"
}

HTTP 201

POST {{base_url}}/api/v1/structure/ownership
Authorization: Bearer {{api_key}}
{
  "parent_id": "{{fund_id}}",
  "subsidiary_id": "{{energy_id}}",
  "percentage": 40,
  "effective_from": "2022-07-01",
  "effective_to": "2032-06-30"
}

HTTP 201

# --- Read back --------------------------------------------------------------

# The entity round-trips with its kind and optional identifiers.
GET {{base_url}}/api/v1/structure/legal-entity/{{holdco_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.name" == "Atlas Holdings plc"
jsonpath "$.data.kind" == "company"
jsonpath "$.data.jurisdiction" == "GB"
jsonpath "$.data.lei" == "213800ABCDEFGHIJKL12"

# An edge round-trips with both ends, its percentage and its dates.
GET {{base_url}}/api/v1/structure/ownership/{{own_opco_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.parent_id" == "{{holdco_id}}"
jsonpath "$.data.subsidiary_id" == "{{opco_id}}"
jsonpath "$.data.percentage" == 100
jsonpath "$.data.effective_from" == "2020-01-01"

# The parent has two subsidiaries.
GET {{base_url}}/api/v1/structure/ownership?filter[parent_id]={{holdco_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2

# The subsidiary has two shareholders, holding 100% between them.
GET {{base_url}}/api/v1/structure/ownership?filter[subsidiary_id]={{energy_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[*].percentage" includes 60
jsonpath "$.data[*].percentage" includes 40
