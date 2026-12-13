# Guarantees and credit support (#25, #1 §2.C), round-tripped through the
# generated API. Vars: base_url, api_key.
#
# The example of #1 §2.C: a parent guarantees its subsidiary's bank loan,
# so the lender has a second claim, against the parent, if the subsidiary
# cannot pay. The parent's guarantee also covers the subsidiary's lease, so
# one guarantee covers two obligations. A bank's standby letter of credit
# backs the lease, and a comfort letter (not legally binding) is recorded
# for completeness.
#
# All names and identifiers are fictional.

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Credit support example (#25)",
  "provenance": "ASSUMPTION"
}

HTTP 201
[Captures]
structure_id: jsonpath "$.data.id"

# --- Parties ---------------------------------------------------------------------

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Rimu Holdings Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
parent_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Rimu Retail Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
subsidiary_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Pacific Commercial Bank Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
bank_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Southern Property Trust",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
landlord_id: jsonpath "$.data.id"

# --- The subsidiary's obligations ------------------------------------------------

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Working capital facility",
  "instrument_kind": "LOAN",
  "obligor_id": "{{subsidiary_id}}",
  "currency": "NZD",
  "notional_principal": "3000000.00"
}

HTTP 201
[Captures]
loan_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Store lease, Queen Street",
  "instrument_kind": "LEASE",
  "obligor_id": "{{subsidiary_id}}",
  "currency": "NZD",
  "notional_principal": "900000.00"
}

HTTP 201
[Captures]
lease_id: jsonpath "$.data.id"

# --- Guarantee and credit support ------------------------------------------------

# The parent guarantees the loan and the lease, capped at $3.5m.
POST {{base_url}}/api/v1/credit_support/guarantee
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Parent guarantee",
  "guarantor_id": "{{parent_id}}",
  "covered_obligations": ["{{loan_id}}", "{{lease_id}}"],
  "direction": "DOWNSTREAM",
  "liability": "PAYMENT",
  "cap": "3500000.00",
  "currency": "NZD",
  "joint_and_several": false,
  "governing_law": "NZ",
  "effective_date": "2025-04-01",
  "expiry_date": "2030-03-31",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
guarantee_id: jsonpath "$.data.id"

# The bank's standby letter of credit in favour of the landlord.
POST {{base_url}}/api/v1/credit_support/credit-support
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Standby LC No. 4471",
  "kind": "STANDBY_LETTER_OF_CREDIT",
  "provider_id": "{{bank_id}}",
  "beneficiary_id": "{{landlord_id}}",
  "supported_obligations": ["{{lease_id}}"],
  "amount": "250000.00",
  "currency": "NZD",
  "legally_binding": true,
  "effective_date": "2025-04-01",
  "expiry_date": "2027-03-31"
}

HTTP 201
[Captures]
lc_id: jsonpath "$.data.id"

# A comfort letter from the parent to the bank: recorded, not binding.
POST {{base_url}}/api/v1/credit_support/credit-support
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Letter of comfort",
  "kind": "COMFORT_LETTER",
  "provider_id": "{{parent_id}}",
  "beneficiary_id": "{{bank_id}}",
  "supported_obligations": ["{{loan_id}}"],
  "legally_binding": false
}

HTTP 201

# --- Read back -------------------------------------------------------------------

# The guarantee covers both obligations.
GET {{base_url}}/api/v1/credit_support/guarantee/{{guarantee_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.guarantor_id" == "{{parent_id}}"
jsonpath "$.data.covered_obligations" count == 2
jsonpath "$.data.covered_obligations" contains "{{loan_id}}"
jsonpath "$.data.covered_obligations" contains "{{lease_id}}"
jsonpath "$.data.direction" == "DOWNSTREAM"
jsonpath "$.data.liability" == "PAYMENT"
jsonpath "$.data.cap" toFloat == 3500000
jsonpath "$.data.effective_date" == "2025-04-01"

# The letter of credit round-trips.
GET {{base_url}}/api/v1/credit_support/credit-support/{{lc_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.kind" == "STANDBY_LETTER_OF_CREDIT"
jsonpath "$.data.provider_id" == "{{bank_id}}"
jsonpath "$.data.beneficiary_id" == "{{landlord_id}}"
jsonpath "$.data.supported_obligations[0]" == "{{lease_id}}"
jsonpath "$.data.legally_binding" == true

# Besides its guarantee, the parent provides one piece of credit support:
# the comfort letter.
GET {{base_url}}/api/v1/credit_support/credit-support?filter[provider_id]={{parent_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 1

# --- Read model: expiring by a date (DD10, queries/expiring_by.sql) ------------

# By the end of 2030 the letter of credit (March 2027) and then the parent
# guarantee (March 2030) lapse; the comfort letter is open-ended.
QUERY {{base_url}}/api/v1/credit_support/credit-support/actions/expiring_by
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "cutoff": "2030-12-31"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[0].support_id" == "{{lc_id}}"
jsonpath "$.data[0].kind" == "STANDBY_LETTER_OF_CREDIT"
jsonpath "$.data[0].beneficiary_id" == "{{landlord_id}}"
jsonpath "$.data[1].support_id" == "{{guarantee_id}}"
jsonpath "$.data[1].kind" == "GUARANTEE"
jsonpath "$.data[1].provider_id" == "{{parent_id}}"
jsonpath "$.data[1].amount" toFloat == 3500000

# The expiry date itself is included.
QUERY {{base_url}}/api/v1/credit_support/credit-support/actions/expiring_by
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "cutoff": "2027-03-31"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 1
jsonpath "$.data[0].support_id" == "{{lc_id}}"

# --- Date order (#27, db/date_order.sql) ----------------------------------------

# A guarantee cannot expire before it takes effect.
POST {{base_url}}/api/v1/credit_support/guarantee
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ASSUMPTION",
  "name": "Guarantee expiring before it starts",
  "guarantor_id": "{{parent_id}}",
  "covered_obligations": ["{{loan_id}}"],
  "effective_date": "2026-01-01",
  "expiry_date": "2025-12-31"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "guarantee_effective_before_expiry"
