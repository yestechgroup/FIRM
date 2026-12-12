-- Guarantees and other credit support of a structure expiring on or before
-- a date, soonest first (CreditSupportRepository.expiringBy,
-- model/credit_support/credit_support.ddd). Open-ended support carries no
-- expiry date and never appears.
SELECT support_id, name, kind, provider_id, beneficiary_id, expiry_date,
       amount, currency, provenance
FROM (
    SELECT
        g.id AS support_id,
        g.name,
        'GUARANTEE' AS kind,
        g.guarantor_id AS provider_id,
        g.beneficiary_id,
        g.expiry_date,
        g.cap::text AS amount,
        g.currency,
        g.provenance
    FROM credit_support.guarantee g
    WHERE g.deleted_at IS NULL
      AND g.structure_id = :structure
      AND g.expiry_date IS NOT NULL
      AND g.expiry_date <= :cutoff
    UNION ALL
    SELECT
        cs.id,
        cs.name,
        cs.kind,
        cs.provider_id,
        cs.beneficiary_id,
        cs.expiry_date,
        cs.amount::text,
        cs.currency,
        cs.provenance
    FROM credit_support.credit_support cs
    WHERE cs.deleted_at IS NULL
      AND cs.structure_id = :structure
      AND cs.expiry_date IS NOT NULL
      AND cs.expiry_date <= :cutoff
) support
ORDER BY expiry_date, name
