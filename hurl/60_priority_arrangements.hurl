# Priority arrangements and intercreditor agreements (#26, #1 §2.A, §3),
# round-tripped through the generated API, plus the structure membership
# (#60) and provenance (#28) rules. Vars: base_url, api_key.
#
# The structure, in NZ dollars:
#
#   Bank A      $600k senior term loan
#   Bank B      $250k senior term loan
#   Mezz Fund   $300k mezzanine notes
#
# - Bank A and Bank B rank pari passu generally (an intercreditor
#   agreement among the three lenders), but Bank A ranks ahead of Bank B
#   over the proceeds of the property: one arrangement over a named asset
#   pool, which beats the general one there (#1 §2.A).
# - The mezzanine notes are contractually subordinated to both senior
#   loans under the same agreement.
#
# `firm-model` (`priority::resolve`) turns these into ranking classes:
# over the property [A], [B], [Mezz]; elsewhere [A, B], [Mezz].
#
# All names and identifiers are fictional.

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Priority arrangements example (#26)",
  "subject": "Kowhai Logistics Ltd",
  "analysis_date": "2026-12-31",
  "reporting_currency": "NZD",
  "jurisdiction": "NZ",
  "provenance": "ASSUMPTION",
  "description": "Pari passu generally, Bank A first over the property, mezzanine subordinated."
}

HTTP 201
[Captures]
structure_id: jsonpath "$.data.id"
[Asserts]
jsonpath "$.data.reporting_currency" == "NZD"

# Provenance is required on every record (#28): a structure without it is
# refused.
POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "No provenance"
}

HTTP 422

# Membership is required (#60): a record without a structure is refused.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "legal_name": "Orphan Ltd",
  "entity_type": "registeredEntity",
  "provenance": "VERIFIED"
}

HTTP 422

# --- Parties ---------------------------------------------------------------------

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "legal_name": "Kowhai Logistics Ltd",
  "entity_type": "registeredEntity",
  "provenance": "VERIFIED",
  "provenance_source": "NZ Companies Office extract",
  "provenance_date": "2026-12-01"
}

HTTP 201
[Captures]
company_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "legal_name": "Bank A Ltd",
  "entity_type": "registeredEntity",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
bank_a_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "legal_name": "Bank B Ltd",
  "entity_type": "registeredEntity",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
bank_b_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "legal_name": "Mezz Fund LP",
  "entity_type": "registeredEntity",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
mezz_fund_id: jsonpath "$.data.id"

# --- Asset and obligations -------------------------------------------------------

POST {{base_url}}/api/v1/collateral/asset
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Depot, 4 Wharf Road",
  "asset_class": "REAL_PROPERTY",
  "owner_id": "{{company_id}}",
  "identifiers": [],
  "valuations": [],
  "provenance": "ATTESTED",
  "attested_by": "Directors' asset register"
}

HTTP 201
[Captures]
property_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Bank A term loan",
  "instrument_kind": "LOAN",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "600000.00",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
loan_a_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Bank B term loan",
  "instrument_kind": "LOAN",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "250000.00",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
loan_b_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "12% mezzanine notes due 2030",
  "instrument_kind": "MEZZANINE",
  "obligor_id": "{{company_id}}",
  "currency": "NZD",
  "notional_principal": "300000.00",
  "provenance": "ATTESTED",
  "attested_by": "Audit firm"
}

HTTP 201
[Captures]
mezz_id: jsonpath "$.data.id"

# An amount without its currency breaks a design invariant (#60, DD5).
# Under the Workers topology it is enforced by a CHECK constraint
# (db/invariants.sql), which the workers answer as 422.
POST {{base_url}}/api/v1/security_interests/security-interest
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Capped mortgage with no currency",
  "kind": "MORTGAGE",
  "grantor_id": "{{company_id}}",
  "secured_party_id": "{{bank_a_id}}",
  "assets": ["{{property_id}}"],
  "secured_obligations": ["{{loan_a_id}}"],
  "maximum_secured_amount": "500000.00",
  "provenance": "ASSUMPTION"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "security_interest_maximum_secured_amount_has_currency"

# --- Intercreditor agreement -----------------------------------------------------

POST {{base_url}}/api/v1/priority/intercreditor-agreement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "name": "Intercreditor deed, senior and mezzanine facilities",
  "parties": ["{{company_id}}", "{{bank_a_id}}", "{{bank_b_id}}", "{{mezz_fund_id}}"],
  "security_agent_id": "{{bank_a_id}}",
  "governing_law": "NZ",
  "agreement_date": "2025-06-30",
  "effective_from": "2025-06-30",
  "enforcement_restrictions": "120-day standstill for the mezzanine lender after an enforcement notice.",
  "provenance": "VERIFIED",
  "provenance_source": "Executed intercreditor deed"
}

HTTP 201
[Captures]
agreement_id: jsonpath "$.data.id"

# --- Priority arrangements -------------------------------------------------------

# Bank A and Bank B rank pari passu in the company's estate.
POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_a_id}}",
  "junior_id": "{{loan_b_id}}",
  "relation": "RANKS_EQUAL",
  "basis": "INTERCREDITOR",
  "debtor_id": "{{company_id}}",
  "asset_pool": [],
  "agreement_id": "{{agreement_id}}",
  "effective_from": "2025-06-30",
  "legal_reference": "Intercreditor deed cl. 3.1",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
pari_passu_id: jsonpath "$.data.id"

# ... but Bank A ranks ahead of Bank B over the property.
POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_a_id}}",
  "junior_id": "{{loan_b_id}}",
  "relation": "RANKS_AHEAD",
  "basis": "SECURITY",
  "debtor_id": "{{company_id}}",
  "asset_pool": ["{{property_id}}"],
  "jurisdiction": "NZ",
  "effective_from": "2024-03-02",
  "legal_reference": "First-registered mortgage, Land Transfer Act 2017",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
property_priority_id: jsonpath "$.data.id"

# The mezzanine notes are subordinated to both senior loans.
POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_a_id}}",
  "junior_id": "{{mezz_id}}",
  "relation": "SUBORDINATED",
  "basis": "INTERCREDITOR",
  "debtor_id": "{{company_id}}",
  "asset_pool": [],
  "agreement_id": "{{agreement_id}}",
  "conditions": "Turnover of recoveries until the senior debt is paid in full.",
  "legal_reference": "Intercreditor deed cl. 4.1",
  "provenance": "VERIFIED"
}

HTTP 201

POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_b_id}}",
  "junior_id": "{{mezz_id}}",
  "relation": "SUBORDINATED",
  "basis": "INTERCREDITOR",
  "debtor_id": "{{company_id}}",
  "asset_pool": [],
  "agreement_id": "{{agreement_id}}",
  "legal_reference": "Intercreditor deed cl. 4.1",
  "provenance": "VERIFIED"
}

HTTP 201

# --- Read back -------------------------------------------------------------------

# The property-specific arrangement round-trips with its pool and context.
GET {{base_url}}/api/v1/priority/priority-arrangement/{{property_priority_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.structure_id" == "{{structure_id}}"
jsonpath "$.data.senior_id" == "{{loan_a_id}}"
jsonpath "$.data.junior_id" == "{{loan_b_id}}"
jsonpath "$.data.relation" == "RANKS_AHEAD"
jsonpath "$.data.basis" == "SECURITY"
jsonpath "$.data.asset_pool" count == 1
jsonpath "$.data.asset_pool[0]" == "{{property_id}}"
jsonpath "$.data.jurisdiction" == "NZ"
jsonpath "$.data.provenance" == "VERIFIED"

# The general arrangement has an empty pool and comes from the agreement.
GET {{base_url}}/api/v1/priority/priority-arrangement/{{pari_passu_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.relation" == "RANKS_EQUAL"
jsonpath "$.data.asset_pool" count == 0
jsonpath "$.data.agreement_id" == "{{agreement_id}}"

# The agreement round-trips with its four parties.
GET {{base_url}}/api/v1/priority/intercreditor-agreement/{{agreement_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.parties" count == 4
jsonpath "$.data.security_agent_id" == "{{bank_a_id}}"
jsonpath "$.data.provenance_source" == "Executed intercreditor deed"

# The agreement's arrangements, by the agreement reference.
GET {{base_url}}/api/v1/priority/priority-arrangement?filter[agreement_id]={{agreement_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 3

# The whole structure loads by its reference (#60): all four arrangements.
GET {{base_url}}/api/v1/priority/priority-arrangement?filter[structure_id]={{structure_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4

# ... and all four parties.
GET {{base_url}}/api/v1/entities/legal-entity?filter[structure_id]={{structure_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4

# --- Read model: in force on a date (DD10, queries/in_force_on.sql) ------------

# A letter of priority that applied until the intercreditor deed replaced
# it: Bank B's loan ahead of Bank A's, through 29 June 2025.
POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_b_id}}",
  "junior_id": "{{loan_a_id}}",
  "relation": "RANKS_AHEAD",
  "basis": "CONTRACT",
  "debtor_id": "{{company_id}}",
  "asset_pool": [],
  "effective_from": "2024-06-01",
  "effective_to": "2025-06-29",
  "legal_reference": "Letter of priority, superseded by the intercreditor deed",
  "provenance": "VERIFIED"
}

HTTP 201
[Captures]
letter_id: jsonpath "$.data.id"

# Before the first mortgage was registered only the two open-ended
# subordinations applied.
QUERY {{base_url}}/api/v1/priority/priority-arrangement/actions/in_force_on
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "day": "2024-01-01"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[*].relation" contains "SUBORDINATED"

# On its last day the letter still applies (both ends are inclusive); the
# deed's pari passu ranking has not started.
QUERY {{base_url}}/api/v1/priority/priority-arrangement/actions/in_force_on
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "day": "2025-06-29"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4
jsonpath "$.data[*].arrangement_id" contains "{{letter_id}}"
jsonpath "$.data[*].arrangement_id" not contains "{{pari_passu_id}}"

# The next day the deed takes over.
QUERY {{base_url}}/api/v1/priority/priority-arrangement/actions/in_force_on
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "day": "2025-06-30"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4
jsonpath "$.data[*].arrangement_id" contains "{{pari_passu_id}}"
jsonpath "$.data[*].arrangement_id" not contains "{{letter_id}}"
jsonpath "$.data[?(@.arrangement_id == '{{property_priority_id}}')].effective_from" nth 0 == "2024-03-02"

# --- Date order (#27, db/date_order.sql) ----------------------------------------

# An arrangement cannot end before it starts.
POST {{base_url}}/api/v1/priority/priority-arrangement
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "senior_id": "{{loan_a_id}}",
  "junior_id": "{{loan_b_id}}",
  "relation": "RANKS_AHEAD",
  "basis": "CONTRACT",
  "asset_pool": [],
  "effective_from": "2025-07-01",
  "effective_to": "2025-06-30",
  "provenance": "ASSUMPTION"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "priority_arrangement_period_ordered"
