# Assets and valuations (#23, #3 §4.2), round-tripped through the generated
# API. Vars: base_url, api_key.
#
# The example from #3 §4.2: a property with a $2m market value that would
# realise only $1.5m in a forced sale, owned by the obligor, plus a
# receivables book with an impairment adjustment.
#
# All names and identifiers are fictional.

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Collateral and valuations example (#23)",
  "provenance": "ASSUMPTION"
}

HTTP 201
[Captures]
structure_id: jsonpath "$.data.id"

# --- Owner ---------------------------------------------------------------------

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Tasman Logistics Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
owner_id: jsonpath "$.data.id"

# --- Assets ----------------------------------------------------------------------

# The property: two valuations from the same report, one per basis.
POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Warehouse, 40 Quay Road",
  "asset_class": "REAL_PROPERTY",
  "owner_id": "{{owner_id}}",
  "identifiers": [
    {
      "identifier": "NA123/45",
      "scheme_name": "Record of title"
    }
  ],
  "location": "40 Quay Road, Auckland",
  "situs": "NZ",
  "valuations": [
    {
      "basis": "MARKET",
      "amount": "2000000.00",
      "currency": "NZD",
      "valuation_date": "2026-06-30",
      "valuer": "Harbourside Valuers Ltd",
      "reference": "HV-2026-118",
      "provenance": "VALUATION",
      "adjustments": []
    },
    {
      "basis": "FORCED_SALE",
      "amount": "1500000.00",
      "currency": "NZD",
      "valuation_date": "2026-06-30",
      "valuer": "Harbourside Valuers Ltd",
      "reference": "HV-2026-118",
      "provenance": "VALUATION",
      "adjustments": []
    }
  ],
  "realisation_cost_percentage": "3.5",
  "time_to_realise_months": 6
}

HTTP 201
[Captures]
property_id: jsonpath "$.data.id"

# The receivables book: book value with an impairment for doubtful debts.
POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Trade receivables",
  "asset_class": "RECEIVABLES",
  "owner_id": "{{owner_id}}",
  "situs": "NZ",
  "valuations": [
    {
      "basis": "BOOK",
      "amount": "850000.00",
      "currency": "NZD",
      "valuation_date": "2026-06-30",
      "valuer": "Directors",
      "provenance": "ATTESTED",
      "adjustments": [
        {
          "kind": "BAD_DEBT",
          "amount": "-120000.00",
          "effective_date": "2026-06-30",
          "reason": "Debtors over 120 days"
        }
      ]
    }
  ],
  "realisation_cost": "25000.00",
  "realisation_currency": "NZD",
  "time_to_realise_months": 3
}

HTTP 201
[Captures]
receivables_id: jsonpath "$.data.id"

# --- Read back -------------------------------------------------------------------

# Market and forced-sale values are kept apart.
GET {{base_url}}/api/v1/collateral/asset/{{property_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.asset_class" == "REAL_PROPERTY"
jsonpath "$.data.owner_id" == "{{owner_id}}"
jsonpath "$.data.situs" == "NZ"
jsonpath "$.data.identifiers[0].identifier" == "NA123/45"
jsonpath "$.data.valuations" count == 2
jsonpath "$.data.valuations[?(@.basis == 'MARKET')].amount" nth 0 toFloat == 2000000
jsonpath "$.data.valuations[?(@.basis == 'FORCED_SALE')].amount" nth 0 toFloat == 1500000
jsonpath "$.data.realisation_cost_percentage" toFloat == 3.5
jsonpath "$.data.time_to_realise_months" == 6

# The impairment round-trips on the receivables valuation.
GET {{base_url}}/api/v1/collateral/asset/{{receivables_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.valuations[0].provenance" == "ATTESTED"
jsonpath "$.data.valuations[0].adjustments[0].kind" == "BAD_DEBT"
jsonpath "$.data.valuations[0].adjustments[0].amount" toFloat == -120000

# The owner's assets.
GET {{base_url}}/api/v1/collateral/asset?filter[owner_id]={{owner_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2

# --- Read model: valuations as of a date (DD10, queries/valuations_as_of.sql) --

# Plant valued twice: the later valuation supersedes the earlier one.
POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ATTESTED",
  "name": "Plant and machinery",
  "asset_class": "PLANT_AND_EQUIPMENT",
  "owner_id": "{{owner_id}}",
  "valuations": [
    {
      "basis": "BOOK",
      "amount": "500000.00",
      "currency": "NZD",
      "valuation_date": "2025-06-30",
      "provenance": "ATTESTED",
      "adjustments": []
    },
    {
      "basis": "BOOK",
      "amount": "420000.00",
      "currency": "NZD",
      "valuation_date": "2026-06-30",
      "provenance": "ATTESTED",
      "adjustments": []
    }
  ]
}

HTTP 201
[Captures]
plant_id: jsonpath "$.data.id"

# At the end of 2025 only the plant had been valued, at its first value.
QUERY {{base_url}}/api/v1/collateral/asset/actions/valuations_as_of
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "asOf": "2025-12-31"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 1
jsonpath "$.data[0].asset_id" == "{{plant_id}}"
jsonpath "$.data[0].valuation_date" == "2025-06-30"
jsonpath "$.data[0].amount" toFloat == 500000

# A year later: the plant at its second value, the property on both of its
# bases (market and forced sale kept apart), and the receivables at book.
QUERY {{base_url}}/api/v1/collateral/asset/actions/valuations_as_of
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "asOf": "2026-12-31"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4
jsonpath "$.data[?(@.asset_id == '{{plant_id}}')].amount" nth 0 toFloat == 420000
jsonpath "$.data[?(@.asset_id == '{{property_id}}')].basis" contains "MARKET"
jsonpath "$.data[?(@.asset_id == '{{property_id}}')].basis" contains "FORCED_SALE"
jsonpath "$.data[?(@.asset_id == '{{receivables_id}}')].amount" nth 0 toFloat == 850000

# A missing parameter is refused by name.
QUERY {{base_url}}/api/v1/collateral/asset/actions/valuations_as_of
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}"
}

HTTP 422
[Asserts]
jsonpath "$.error.details[0].field" == "asOf"
