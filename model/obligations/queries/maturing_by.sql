-- Obligations of a structure maturing on or before a date, soonest first
-- (FinancialObligationRepository.maturingBy,
-- model/obligations/obligations.ddd). Perpetual instruments and equity carry
-- no maturity date and never appear.
SELECT
    fo.id AS obligation_id,
    fo.name,
    fo.instrument_kind,
    fo.obligor_id,
    fo.maturity_date,
    fo.currency,
    fo.notional_principal::text AS notional_principal,
    fo.outstanding_principal::text AS outstanding_principal,
    fo.provenance
FROM obligations.financial_obligation fo
WHERE fo.deleted_at IS NULL
  AND fo.structure_id = :structure
  AND fo.maturity_date IS NOT NULL
  AND fo.maturity_date <= :cutoff
ORDER BY fo.maturity_date, fo.name
