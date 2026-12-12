-- Priority arrangements of a structure that apply on a date
-- (PriorityArrangementRepository.inForceOn, model/priority/priority.ddd).
-- effective_from is the first day and effective_to the last day the
-- arrangement applies; an absent end leaves that side of the period open.
SELECT
    pa.id AS arrangement_id,
    pa.senior_id,
    pa.junior_id,
    pa.relation,
    pa.basis,
    pa.debtor_id,
    pa.agreement_id,
    pa.effective_from,
    pa.effective_to,
    pa.provenance
FROM priority.priority_arrangement pa
WHERE pa.deleted_at IS NULL
  AND pa.structure_id = :structure
  AND (pa.effective_from IS NULL OR pa.effective_from <= :day)
  AND (pa.effective_to IS NULL OR pa.effective_to >= :day)
ORDER BY pa.effective_from NULLS FIRST, pa.id
