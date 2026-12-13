# Example capital structure (#21, #1 §2.A), round-tripped through the
# generated API. Vars: base_url, api_key.
#
# The table from #1 §2.A, for one obligor, in US dollars:
#
#   Instrument                         Kind               Amount   Held by
#   Senior secured term loan           LOAN               $5m      Meridian Bank (100%)
#   6.25% senior unsecured notes 2031  BOND               $3m      Kestrel 60%, Larch 40%
#   Shareholder loan notes             SUBORDINATED_DEBT  $2m      Harbour Group Holdings
#   Mezzanine facility                 MEZZANINE          $1m      Ashgrove Capital
#   Ordinary shares                    ORDINARY_EQUITY    $4m      Harbour Group Holdings
#
# The ranking column of #1 §2.A (1, 2, 3, 4, residual) is not stored on the
# obligations: it is a relationship between them, modelled by priority
# arrangements (#26). Whether the term loan is secured follows from the
# security interests over the obligor's assets (#24).
#
# All names and identifiers are fictional. The LEI has valid ISO 7064
# MOD 97-10 check digits and the ISIN a valid ISO 6166 check digit.

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Capital structure example (#21)",
  "provenance": "ASSUMPTION"
}

HTTP 201
[Captures]
structure_id: jsonpath "$.data.id"

# --- Parties ---------------------------------------------------------------

# The obligor.

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Harbour Foods Ltd",
  "entity_type": "registeredEntity",
  "entity_category": "GENERAL",
  "legal_jurisdiction": {
    "country": "GB"
  },
  "registration_authority_id": "RA000585",
  "registration_authority_entity_id": "09990101",
  "lei": "984500HARBOURFOOD192",
  "status": "ACTIVE"
}

HTTP 201
[Captures]
obligor_id: jsonpath "$.data.id"

# Its parent: shareholder and subordinated lender.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Harbour Group Holdings Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
parent_id: jsonpath "$.data.id"

# Senior lender.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Meridian Bank plc",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
bank_id: jsonpath "$.data.id"

# Note trustee.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Sterling Trustees Ltd",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
trustee_id: jsonpath "$.data.id"

# Noteholders.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Kestrel Pension Scheme",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
kestrel_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Larch Asset Management LLP",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
larch_id: jsonpath "$.data.id"

# Mezzanine lender.
POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Ashgrove Capital Partners LP",
  "entity_type": "registeredEntity",
  "legal_jurisdiction": {
    "country": "GB"
  }
}

HTTP 201
[Captures]
ashgrove_id: jsonpath "$.data.id"

# --- Obligations and capital instruments ------------------------------------

# $5m term loan. ACTUS can simulate it: a principal-at-maturity contract
# (PAM) seen from the borrower (RPL), with its full ACTUS terms.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Senior secured term loan",
  "instrument_kind": "LOAN",
  "obligor_id": "{{obligor_id}}",
  "holder_representative_id": "{{bank_id}}",
  "identifiers": [
    {
      "identifier": "HF-TLA-2025",
      "scheme_name": "Facility agreement"
    }
  ],
  "currency": "USD",
  "notional_principal": "5000000.00",
  "outstanding_principal": "5000000.00",
  "accrued_interest": "76562.50",
  "nominal_interest_rate": "6.125",
  "status_date": "2026-06-30",
  "initial_exchange_date": "2025-07-01",
  "maturity_date": "2030-07-01",
  "performance": "PF",
  "actus_contract_type": "PAM",
  "actus_contract_role": "RPL",
  "actus_terms": {
    "contractType": "PAM",
    "contractID": "HF-TLA-2025",
    "contractRole": "RPL",
    "statusDate": "2026-06-30T00:00:00",
    "initialExchangeDate": "2025-07-01T00:00:00",
    "maturityDate": "2030-07-01T00:00:00",
    "notionalPrincipal": "5000000",
    "nominalInterestRate": 0.06125,
    "cycleAnchorDateOfInterestPayment": "2025-10-01T00:00:00",
    "cycleOfInterestPayment": "P3ML0",
    "dayCountConvention": "A365",
    "currency": "USD"
  }
}

HTTP 201
[Captures]
loan_id: jsonpath "$.data.id"

# $3m listed notes: 3,000 notes of $1,000, represented by a trustee.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "6.25% senior unsecured notes due 2031",
  "instrument_kind": "BOND",
  "obligor_id": "{{obligor_id}}",
  "holder_representative_id": "{{trustee_id}}",
  "isin": "XS2999000016",
  "cfi_code": "DBFUFR",
  "currency": "USD",
  "notional_principal": "3000000.00",
  "nominal_interest_rate": "6.25",
  "quantity": "3000",
  "status_date": "2026-06-30",
  "initial_exchange_date": "2026-03-15",
  "maturity_date": "2031-03-15",
  "performance": "PF",
  "actus_contract_type": "PAM",
  "actus_contract_role": "RPL"
}

HTTP 201
[Captures]
notes_id: jsonpath "$.data.id"

# $2m subordinated shareholder loan.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Shareholder loan notes",
  "instrument_kind": "SUBORDINATED_DEBT",
  "obligor_id": "{{obligor_id}}",
  "currency": "USD",
  "notional_principal": "2000000.00",
  "nominal_interest_rate": "8.00",
  "initial_exchange_date": "2024-01-01",
  "maturity_date": "2032-01-01",
  "description": "Subordinated to all senior debt under the intercreditor agreement."
}

HTTP 201
[Captures]
sub_id: jsonpath "$.data.id"

# $1m mezzanine facility.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Mezzanine facility",
  "instrument_kind": "MEZZANINE",
  "obligor_id": "{{obligor_id}}",
  "currency": "USD",
  "notional_principal": "1000000.00",
  "nominal_interest_rate": "11.50",
  "initial_exchange_date": "2025-07-01",
  "maturity_date": "2031-07-01"
}

HTTP 201
[Captures]
mezz_id: jsonpath "$.data.id"

# $4m ordinary equity: 4,000,000 shares of $1, the residual claim. No
# principal is owed; notional_principal is the paid-in capital.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "name": "Ordinary shares of $1",
  "instrument_kind": "ORDINARY_EQUITY",
  "obligor_id": "{{obligor_id}}",
  "currency": "USD",
  "notional_principal": "4000000.00",
  "quantity": "4000000",
  "actus_contract_type": "STK"
}

HTTP 201
[Captures]
equity_id: jsonpath "$.data.id"

# --- Holdings -----------------------------------------------------------------

# The bank holds the whole term loan.
POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{loan_id}}",
  "holder_id": "{{bank_id}}",
  "principal_held": "5000000.00",
  "percentage_held": "100"
}

HTTP 201

# The notes are split between two noteholders.
POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{notes_id}}",
  "holder_id": "{{kestrel_id}}",
  "principal_held": "1800000.00",
  "quantity_held": "1800",
  "percentage_held": "60"
}

HTTP 201
[Captures]
kestrel_holding_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{notes_id}}",
  "holder_id": "{{larch_id}}",
  "principal_held": "1200000.00",
  "quantity_held": "1200",
  "percentage_held": "40"
}

HTTP 201

POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{sub_id}}",
  "holder_id": "{{parent_id}}",
  "principal_held": "2000000.00",
  "percentage_held": "100"
}

HTTP 201

POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{mezz_id}}",
  "holder_id": "{{ashgrove_id}}",
  "principal_held": "1000000.00",
  "percentage_held": "100"
}

HTTP 201

POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{equity_id}}",
  "holder_id": "{{parent_id}}",
  "quantity_held": "4000000",
  "percentage_held": "100"
}

HTTP 201

# --- Read back ------------------------------------------------------------------

# The term loan round-trips with its amounts, dates, ACTUS codes and terms.
GET {{base_url}}/api/v1/obligations/financial-obligation/{{loan_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.instrument_kind" == "LOAN"
jsonpath "$.data.obligor_id" == "{{obligor_id}}"
jsonpath "$.data.currency" == "USD"
jsonpath "$.data.notional_principal" toFloat == 5000000
jsonpath "$.data.accrued_interest" toFloat == 76562.5
jsonpath "$.data.nominal_interest_rate" toFloat == 6.125
jsonpath "$.data.maturity_date" == "2030-07-01"
jsonpath "$.data.performance" == "PF"
jsonpath "$.data.actus_contract_type" == "PAM"
jsonpath "$.data.actus_terms.contractType" == "PAM"
jsonpath "$.data.actus_terms.cycleOfInterestPayment" == "P3ML0"
jsonpath "$.data.identifiers[0].identifier" == "HF-TLA-2025"

# The notes round-trip with their ISIN, CFI code and trustee.
GET {{base_url}}/api/v1/obligations/financial-obligation/{{notes_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.isin" == "XS2999000016"
jsonpath "$.data.cfi_code" == "DBFUFR"
jsonpath "$.data.holder_representative_id" == "{{trustee_id}}"
jsonpath "$.data.quantity" toFloat == 3000

# The obligor's capital structure: the five instruments of #1 §2.A.
GET {{base_url}}/api/v1/obligations/financial-obligation?filter[obligor_id]={{obligor_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 5

# The notes have two holders.
GET {{base_url}}/api/v1/obligations/holding?filter[financial_obligation_id]={{notes_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2

# A holding round-trips.
GET {{base_url}}/api/v1/obligations/holding/{{kestrel_holding_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.holder_id" == "{{kestrel_id}}"
jsonpath "$.data.principal_held" toFloat == 1800000
jsonpath "$.data.percentage_held" toFloat == 60

# The parent holds the shareholder loan notes and the ordinary shares.
GET {{base_url}}/api/v1/obligations/holding?filter[holder_id]={{parent_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2

# --- Read model: maturing by a date (DD10, queries/maturing_by.sql) ------------

# By mid-2031 the senior loan and the notes fall due, soonest first; the
# mezzanine facility (July 2031), the loan notes (2032) and the shares
# (no maturity) do not.
QUERY {{base_url}}/api/v1/obligations/financial-obligation/actions/maturing_by
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "cutoff": "2031-06-30"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
jsonpath "$.data[0].obligation_id" == "{{loan_id}}"
jsonpath "$.data[0].maturity_date" == "2030-07-01"
jsonpath "$.data[1].obligation_id" == "{{notes_id}}"
jsonpath "$.data[1].instrument_kind" == "BOND"

# Nothing matures before the senior loan.
QUERY {{base_url}}/api/v1/obligations/financial-obligation/actions/maturing_by
Authorization: Bearer {{api_key}}
{
  "structure": "{{structure_id}}",
  "cutoff": "2030-06-30"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 0

# The route is QUERY; POST with the method override works for clients that
# cannot send it.
POST {{base_url}}/api/v1/obligations/financial-obligation/actions/maturing_by
Authorization: Bearer {{api_key}}
X-HTTP-Method-Override: QUERY
{
  "structure": "{{structure_id}}",
  "cutoff": "2040-01-01"
}

HTTP 200
[Asserts]
jsonpath "$.data" count == 4

# --- Dated holdings and date order (#27) ----------------------------------------

# Ashgrove assigns a third of its mezzanine participation to Kestrel on
# 1 April 2026: the assignor's holding of that share ends the day before,
# the assignee's starts on it.
POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "financial_obligation_id": "{{mezz_id}}",
  "holder_id": "{{ashgrove_id}}",
  "principal_held": "500000.00",
  "effective_from": "2025-07-01",
  "effective_to": "2026-03-31"
}

HTTP 201
[Captures]
assigned_share_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "provenance_source": "Transfer certificate dated 1 April 2026",
  "financial_obligation_id": "{{mezz_id}}",
  "holder_id": "{{kestrel_id}}",
  "principal_held": "500000.00",
  "effective_from": "2026-04-01"
}

HTTP 201

GET {{base_url}}/api/v1/obligations/holding/{{assigned_share_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.effective_from" == "2025-07-01"
jsonpath "$.data.effective_to" == "2026-03-31"

# A holding cannot end before it starts (db/date_order.sql) ...
POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ASSUMPTION",
  "financial_obligation_id": "{{mezz_id}}",
  "holder_id": "{{kestrel_id}}",
  "effective_from": "2026-04-01",
  "effective_to": "2026-03-31"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "holding_period_ordered"

# ... but a one-day holding is fine: end dates are inclusive.
POST {{base_url}}/api/v1/obligations/holding
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ASSUMPTION",
  "financial_obligation_id": "{{mezz_id}}",
  "holder_id": "{{larch_id}}",
  "effective_from": "2026-04-01",
  "effective_to": "2026-04-01"
}

HTTP 201

# An obligation cannot mature before it is drawn or issued.
POST {{base_url}}/api/v1/obligations/financial-obligation
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "ASSUMPTION",
  "name": "Loan maturing before drawdown",
  "instrument_kind": "LOAN",
  "obligor_id": "{{obligor_id}}",
  "currency": "NZD",
  "notional_principal": "100000.00",
  "initial_exchange_date": "2026-01-01",
  "maturity_date": "2025-12-31"
}

HTTP 422
[Asserts]
jsonpath "$.error.message" contains "financial_obligation_issued_before_maturity"
