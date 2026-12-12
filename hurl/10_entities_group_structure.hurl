# Example group structure (#20, #3 §4.1), round-tripped through the
# generated API. Vars: base_url, api_key.
#
# All names, LEIs and identifiers are fictional. The LEIs have valid
# ISO 7064 MOD 97-10 check digits.
#
#   Atlas Holdings plc (GB, listed, widely held)
#   ├── 100%  Atlas Operations Ltd (GB)      consolidated, IFRS
#   └──  60%  Atlas Energy B.V. (NL)         consolidated, IFRS
#                 └── 25–50%  Northwind Infrastructure Fund SCSp (LU)
#                             holds the rest; register band, not consolidated
#
# Atlas Holdings reports no direct or ultimate parent: its shareholders are
# dispersed (GLEIF reporting exception NO_KNOWN_PERSON).

# --- Financial structure (the analysis workspace, #60) ----------------------------

POST {{base_url}}/api/v1/structures/financial-structure
Authorization: Bearer {{api_key}}
{
  "name": "Group structure example (#20)",
  "provenance": "ASSUMPTION"
}

HTTP 201
[Captures]
structure_id: jsonpath "$.data.id"

# --- Entities ---------------------------------------------------------------

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Atlas Holdings plc",
  "legal_name_language": "en",
  "entity_type": "registeredEntity",
  "entity_category": "GENERAL",
  "other_legal_form": "public limited company",
  "legal_jurisdiction": {
    "country": "GB",
    "country_subdivisions": [
      { "code": "GB-ENG", "name": "England", "subdivision_type": "Country" }
    ]
  },
  "registration_authority_id": "RA000585",
  "registration_authority_entity_id": "09990001",
  "lei": "9845001ATLASHOLD0144",
  "lei_registration": {
    "initial_registration_date": "2016-03-01T09:00:00Z",
    "last_update_date": "2026-03-01T09:00:00Z",
    "next_renewal_date": "2027-03-01T09:00:00Z",
    "registration_status": "ISSUED",
    "managing_lou": "9845005LOUMANAGE0552",
    "validation_sources": "FULLY_CORROBORATED",
    "validation_authority_id": "RA000585",
    "validation_authority_entity_id": "09990001"
  },
  "identifiers": [
    { "identifier": "09990001", "scheme": "GB-COH", "scheme_name": "Companies House" }
  ],
  "addresses": [
    {
      "address_type": "registered",
      "first_address_line": "1 Example Square",
      "city": "London",
      "region": "GB-LND",
      "country": "GB",
      "postal_code": "EC2A 1AA"
    },
    {
      "address_type": "headquarters",
      "first_address_line": "Atlas House",
      "additional_address_lines": ["22 Sample Street"],
      "city": "Manchester",
      "country": "GB",
      "postal_code": "M1 1AA"
    }
  ],
  "status": "ACTIVE",
  "founding_date": "2016-02-15",
  "reporting_exceptions": [
    { "category": "DIRECT_ACCOUNTING_CONSOLIDATION_PARENT", "reason": "NO_KNOWN_PERSON" },
    { "category": "ULTIMATE_ACCOUNTING_CONSOLIDATION_PARENT", "reason": "NO_KNOWN_PERSON" }
  ],
  "has_public_listing": true,
  "securities_listings": [
    {
      "market_identifier_code": "XLON",
      "operating_market_identifier_code": "XLON",
      "stock_exchange_jurisdiction": "GB",
      "stock_exchange_name": "London Stock Exchange",
      "security_id_scheme": "isin",
      "security_id": "GB00EXAMPLE0",
      "ticker": "ATLS"
    }
  ],
  "source": {
    "source_type": "officialRegister",
    "verified": true,
    "description": "GLEIF golden copy and Companies House",
    "retrieved_at": "2026-12-01T00:00:00Z"
  }
}

HTTP 201
[Captures]
holdco_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Atlas Operations Ltd",
  "entity_type": "registeredEntity",
  "entity_category": "GENERAL",
  "other_legal_form": "private limited company",
  "legal_jurisdiction": { "country": "GB" },
  "registration_authority_id": "RA000585",
  "registration_authority_entity_id": "09990002",
  "lei": "9845002ATLASOPCO0227",
  "status": "ACTIVE"
}

HTTP 201
[Captures]
opco_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Atlas Energy B.V.",
  "legal_name_language": "nl",
  "entity_type": "registeredEntity",
  "entity_category": "GENERAL",
  "other_legal_form": "besloten vennootschap",
  "legal_jurisdiction": { "country": "NL" },
  "lei": "7245003ATLASNRGY0385",
  "other_names": [
    { "name": "Atlas Energy", "name_type": "TRADING_OR_OPERATING_NAME", "language": "en" }
  ],
  "addresses": [
    {
      "address_type": "registered",
      "first_address_line": "Voorbeeldstraat 1",
      "city": "Rotterdam",
      "region": "NL-ZH",
      "country": "NL",
      "postal_code": "3011 AA"
    }
  ],
  "status": "ACTIVE"
}

HTTP 201
[Captures]
energy_id: jsonpath "$.data.id"

POST {{base_url}}/api/v1/entities/legal-entity
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "legal_name": "Northwind Infrastructure Fund SCSp",
  "entity_type": "registeredEntity",
  "entity_category": "FUND",
  "other_legal_form": "société en commandite spéciale",
  "legal_jurisdiction": { "country": "LU" },
  "lei": "2221004NORTHWIND0417",
  "status": "ACTIVE"
}

HTTP 201
[Captures]
fund_id: jsonpath "$.data.id"

# --- Ownership or control ---------------------------------------------------

# 100%, direct, and the GLEIF accounting-consolidation parent.
POST {{base_url}}/api/v1/entities/ownership-or-control
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "subject_id": "{{opco_id}}",
  "interested_party_id": "{{holdco_id}}",
  "interests": [
    {
      "interest_type": "shareholding",
      "direct_or_indirect": "direct",
      "share": { "exact": 100 },
      "start_date": "2016-04-01"
    },
    {
      "interest_type": "votingRights",
      "direct_or_indirect": "direct",
      "share": { "exact": 100 },
      "start_date": "2016-04-01"
    }
  ],
  "relationship_type": "IS_DIRECTLY_CONSOLIDATED_BY",
  "relationship_status": "ACTIVE",
  "accounting_standard": "IFRS",
  "periods": [
    { "start_date": "2026-01-01", "end_date": "2026-12-31", "period_type": "ACCOUNTING_PERIOD" }
  ]
}

HTTP 201
[Captures]
opco_rel_id: jsonpath "$.data.id"

# 60%, consolidated.
POST {{base_url}}/api/v1/entities/ownership-or-control
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "subject_id": "{{energy_id}}",
  "interested_party_id": "{{holdco_id}}",
  "interests": [
    {
      "interest_type": "shareholding",
      "direct_or_indirect": "direct",
      "share": { "exact": 60 },
      "start_date": "2022-07-01"
    }
  ],
  "relationship_type": "IS_DIRECTLY_CONSOLIDATED_BY",
  "relationship_status": "ACTIVE",
  "accounting_standard": "IFRS"
}

HTTP 201

# A minority stake known only as a register band, self-declared.
POST {{base_url}}/api/v1/entities/ownership-or-control
Authorization: Bearer {{api_key}}
{
  "structure_id": "{{structure_id}}",
  "provenance": "VERIFIED",
  "subject_id": "{{energy_id}}",
  "interested_party_id": "{{fund_id}}",
  "interests": [
    {
      "interest_type": "shareholding",
      "direct_or_indirect": "direct",
      "share": { "exclusive_minimum": 25, "maximum": 50 },
      "start_date": "2022-07-01"
    }
  ],
  "source": { "source_type": "selfDeclaration" }
}

HTTP 201

# --- Read back --------------------------------------------------------------

# The parent round-trips with its jurisdiction, LEI record, addresses,
# identifiers, reporting exceptions and listing.
GET {{base_url}}/api/v1/entities/legal-entity/{{holdco_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.legal_name" == "Atlas Holdings plc"
jsonpath "$.data.entity_type" == "registeredEntity"
jsonpath "$.data.lei" == "9845001ATLASHOLD0144"
jsonpath "$.data.legal_jurisdiction.country" == "GB"
jsonpath "$.data.legal_jurisdiction.country_subdivisions[0].code" == "GB-ENG"
jsonpath "$.data.lei_registration.registration_status" == "ISSUED"
jsonpath "$.data.addresses" count == 2
jsonpath "$.data.identifiers[0].scheme" == "GB-COH"
jsonpath "$.data.reporting_exceptions" count == 2
jsonpath "$.data.securities_listings[0].market_identifier_code" == "XLON"
jsonpath "$.data.source.source_type" == "officialRegister"

# A relationship round-trips with both ends, its interests and shares, and
# its consolidation data.
GET {{base_url}}/api/v1/entities/ownership-or-control/{{opco_rel_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data.subject_id" == "{{opco_id}}"
jsonpath "$.data.interested_party_id" == "{{holdco_id}}"
jsonpath "$.data.interests" count == 2
jsonpath "$.data.interests[0].share.exact" toFloat == 100
jsonpath "$.data.relationship_type" == "IS_DIRECTLY_CONSOLIDATED_BY"
jsonpath "$.data.accounting_standard" == "IFRS"
jsonpath "$.data.periods[0].period_type" == "ACCOUNTING_PERIOD"

# The parent controls two subsidiaries.
GET {{base_url}}/api/v1/entities/ownership-or-control?filter[interested_party_id]={{holdco_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2

# Atlas Energy has two shareholders: one exact, one a band.
GET {{base_url}}/api/v1/entities/ownership-or-control?filter[subject_id]={{energy_id}}
Authorization: Bearer {{api_key}}

HTTP 200
[Asserts]
jsonpath "$.data" count == 2
