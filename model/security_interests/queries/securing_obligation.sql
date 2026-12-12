-- Security interests securing one obligation
-- (SecurityInterestRepository.securingObligation,
-- model/security_interests/security_interests.ddd). Stated ranking order,
-- unranked last.
SELECT
    si.id AS security_interest_id,
    si.name,
    si.kind,
    si.grantor_id,
    si.secured_party_id,
    si.stated_ranking,
    si.maximum_secured_amount::text AS maximum_secured_amount,
    si.currency,
    si.perfected,
    si.provenance
FROM security_interests.security_interest si
JOIN security_interests.security_interest_secured_obligations sso
    ON sso.security_interest_id = si.id
WHERE si.deleted_at IS NULL
  AND sso.financial_obligation_id = :financialObligation
ORDER BY si.stated_ranking NULLS LAST, si.name
