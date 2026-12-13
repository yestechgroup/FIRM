# Security interests (#24, #1 §2.B), round-tripped through the generated
# API. Vars: base_url, api_key.
#
# The structure of #1 §2.B and §4, in NZ dollars:
#
#   Bank A   $600k  first mortgage over the property
#   Bank B   $250k  second mortgage over the same property, and a general
#                   security agreement over all assets
#   Bank A   also holds a fixed charge over the equipment that secures
#            both of its facilities
#
# So one asset (the property) carries two security interests, one
# security interest (the fixed charge) secures two obligations, and one
# obligation (Bank A's term loan) is secured by two assets. The stated
# rankings are what the documents say; the ranking FIRM applies comes from
# priority arrangements (#26).
#
# All names and identifiers are fictional.

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Security interests example (#24)",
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
  "legal_name": "Kauri Manufacturing Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
company_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Bank A Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
bank_a_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Bank B Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "NZ"
  }
}

HTTP 201
[Captures]
bank_b_id: jsonpath "$.data.id"

# --- Assets ----------------------------------------------------------------------

POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Commercial property, 9 Mill Street",
  "asset_class": "REAL_PROPERTY",
  "owner_id": "{{company_id}}",
  "identifiers": [],
  "valuations": [
    {
      "basis": "MARKET",
      "amount": "1000000.00",
      "currency": "NZD",
      "valuation_date": "2026-06-30",
      "provenance": "VALUATION",
      "adjustments": []
    }
  ]
}

HTTP 201
[Captures]
property_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Production line",
  "asset_class": "PLANT_AND_EQUIPMENT",
  "owner_id": "{{company_id}}",
  "identifiers": [],
  "valuations": []
}

HTTP 201
[Captures]
equipment_id: jsonpath "$.data.id"

# --- Obligations -----------------------------------------------------------------

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Bank A term loan",
  "instrument_kind": "LOAN",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "600000.00"
}

HTTP 201
[Captures]
loan_a_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Bank A overdraft",
  "instrument_kind": "LOAN",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "50000.00"
}

HTTP 201
[Captures]
overdraft_a_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Bank B term loan",
  "instrument_kind": "LOAN",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "250000.00"
}

HTTP 201
[Captures]
loan_b_id: jsonpath "$.data.id"

# --- Security interests ----------------------------------------------------------

# Bank A: first mortgage over the property.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "First mortgage over 9 Mill Street",
  "kind": "MORTGAGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_a_id}}",
  "assets": ["{{property_id}}"],
  "secured_obligations": ["{{loan_a_id}}"],
  "stated_ranking": 1,
  "governing_law": "NZ",
  "creation_date": "2024-03-01",
  "registered": true,
  "registration_date": "2024-03-02",
  "registration_reference": "LINZ 12345678.1",
  "perfected": true,
  "perfection_date": "2024-03-02",
  "enforceability": "ENFORCEABLE",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
mortgage_a_id: jsonpath "$.data.id"

# Bank B: second mortgage over the same property.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Second mortgage over 9 Mill Street",
  "kind": "MORTGAGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_b_id}}",
  "assets": ["{{property_id}}"],
  "secured_obligations": ["{{loan_b_id}}"],
  "stated_ranking": 2,
  "governing_law": "NZ",
  "registered": true,
  "registration_date": "2025-01-15",
  "perfected": true,
  "enforceability": "ENFORCEABLE",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
mortgage_b_id: jsonpath "$.data.id"

# Bank B: general security over all present and after-acquired property.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "General security agreement",
  "kind": "GENERAL_SECURITY",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_b_id}}",
  "all_assets": true,
  "assets": [],
  "secured_obligations": ["{{loan_b_id}}"],
  "governing_law": "NZ",
  "registered": true,
  "registration_date": "2025-01-15",
  "registration_reference": "PPSR FS-0001-2025",
  "perfected": true,
  "enforceability": "RESTRICTED",
  "enforcement_restrictions": "Standstill of 90 days under the facility agreement."
}

HTTP 201
[Captures]
gsa_b_id: jsonpath "$.data.id"

# Bank A: a fixed charge over the equipment securing both of its
# facilities (cross-collateralisation), capped at $400k.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Fixed charge over the production line",
  "kind": "FIXED_CHARGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_a_id}}",
  "assets": ["{{equipment_id}}"],
  "secured_obligations": ["{{loan_a_id}}", "{{overdraft_a_id}}"],
  "maximum_secured_amount": "400000.00",
  "currency": "NZD",
  "registered": true,
  "perfected": true,
  "enforceability": "ENFORCEABLE"
}

HTTP 201
[Captures]
charge_a_id: jsonpath "$.data.id"

# --- Read back -------------------------------------------------------------------

# Bank A's mortgage round-trips with its asset, obligation and registration.
GET {{base_url}}/api/v1/security_interests/security-interest/{{mortgage_a_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.kind" == "MORTGAGE"
jsonpath "$.data.grantor_id" == "{{company_id}}"
jsonpath "$.data.secured_party_id" == "{{bank_a_id}}"
jsonpath "$.data.assets" count == 1
jsonpath "$.data.assets[0]" == "{{property_id}}"
jsonpath "$.data.secured_obligations[0]" == "{{loan_a_id}}"
jsonpath "$.data.stated_ranking" == 1
jsonpath "$.data.registered" == true
jsonpath "$.data.registration_date" == "2024-03-02"
jsonpath "$.data.enforceability" == "ENFORCEABLE"

# Bank B's mortgage refers to the same property, ranked second.
GET {{base_url}}/api/v1/security_interests/security-interest/{{mortgage_b_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.assets[0]" == "{{property_id}}"
jsonpath "$.data.secured_party_id" == "{{bank_b_id}}"
jsonpath "$.data.stated_ranking" == 2

# The general security covers all assets without listing them.
GET {{base_url}}/api/v1/security_interests/security-interest/{{gsa_b_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.all_assets" == true
jsonpath "$.data.enforceability" == "RESTRICTED"

# One security interest secures two obligations, with a cap.
GET {{base_url}}/api/v1/security_interests/security-interest/{{charge_a_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.secured_obligations" count == 2
jsonpath "$.data.secured_obligations" contains "{{loan_a_id}}"
jsonpath "$.data.secured_obligations" contains "{{overdraft_a_id}}"
jsonpath "$.data.maximum_secured_amount" toFloat == 400000

# --- Discharged security and date order (#27) ----------------------------------

# Bank A's earlier debenture, discharged when the facilities were
# refinanced: it secures nothing from its discharge date.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "provenance_source": "PPSR discharge notice",
  "name": "Debenture of 2019 (discharged)",
  "kind": "FIXED_CHARGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_a_id}}",
  "assets": [],
  "secured_obligations": [],
  "creation_date": "2019-05-01",
  "discharge_date": "2024-02-29"
}

HTTP 201
[Captures]
discharged_id: jsonpath "$.data.id"

GET {{base_url}}/api/v1/security_interests/security-interest/{{discharged_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.discharge_date" == "2024-02-29"

# A security cannot be discharged before it was created (db/date_order.sql).
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ASSUMPTION",
  "name": "Discharged before created",
  "kind": "FIXED_CHARGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_a_id}}",
  "assets": [],
  "secured_obligations": [],
  "creation_date": "2024-03-01",
  "discharge_date": "2024-02-29"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "security_interest_created_before_discharged"

# The company has granted five security interests, one since discharged.
GET {{base_url}}/api/v1/security_interests/security-interest?filter[grantor_id]={{company_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 5

# --- Read models: by asset and by obligation (DD10, queries/*.sql) -------------

# Over the property: both mortgages in stated ranking order, then Bank B's
# general security (all assets of the property's owner, unranked).
QUERY {{base_url}}/api/v1/security_interests/security-interest/actions/over_asset
Authorization: Bearer {{api_key}}
{
  "asset": "{{property_id}}"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 3
jsonpath "$.data[0].security_interest_id" == "{{mortgage_a_id}}"
jsonpath "$.data[0].stated_ranking" == 1
jsonpath "$.data[1].security_interest_id" == "{{mortgage_b_id}}"
jsonpath "$.data[2].security_interest_id" == "{{gsa_b_id}}"
jsonpath "$.data[2].kind" == "GENERAL_SECURITY"

# Over the equipment: Bank A's capped charge and Bank B's general security.
QUERY {{base_url}}/api/v1/security_interests/security-interest/actions/over_asset
Authorization: Bearer {{api_key}}
{
  "asset": "{{equipment_id}}"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[*].security_interest_id" contains "{{charge_a_id}}"
jsonpath "$.data[*].security_interest_id" contains "{{gsa_b_id}}"
jsonpath "$.data[?(@.security_interest_id == '{{charge_a_id}}')].maximum_secured_amount" nth 0 toFloat == 400000

# Securing Bank A's loan: the first mortgage, then the cross-collateralised
# charge.
QUERY {{base_url}}/api/v1/security_interests/security-interest/actions/securing_obligation
Authorization: Bearer {{api_key}}
{
  "financialObligation": "{{loan_a_id}}"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[0].security_interest_id" == "{{mortgage_a_id}}"
jsonpath "$.data[1].security_interest_id" == "{{charge_a_id}}"

# Securing Bank A's overdraft: the charge only.
QUERY {{base_url}}/api/v1/security_interests/security-interest/actions/securing_obligation
Authorization: Bearer {{api_key}}
{
  "financialObligation": "{{overdraft_a_id}}"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 1
jsonpath "$.data[0].security_interest_id" == "{{charge_a_id}}"
