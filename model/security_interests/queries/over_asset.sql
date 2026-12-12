-- Security interests covering one asset (SecurityInterestRepository.overAsset,
-- model/security_interests/security_interests.ddd). An interest covers the
-- asset when it lists it among its assets, or when it is an all-assets
-- security granted by the asset's owner. Stated ranking order, unranked last.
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
WHERE si.deleted_at IS NULL
  AND (
    EXISTS (
        SELECT 1
        FROM security_interests.security_interest_assets sia
        WHERE sia.security_interest_id = si.id
          AND sia.asset_id = :asset
    )
    OR (
        si.all_assets IS TRUE
        AND si.grantor_id = (
            SELECT a.owner_id FROM collateral.asset a WHERE a.id = :asset
        )
    )
  )
ORDER BY si.stated_ranking NULLS LAST, si.name
