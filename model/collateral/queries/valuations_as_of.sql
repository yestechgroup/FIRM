-- Each asset of a structure with its latest valuation on each basis on or
-- before a date (AssetRepository.valuationsAsOf,
-- model/collateral/collateral.ddd). Bases are kept apart: a market value
-- and a forced-sale value of the same date are both returned. Valuations
-- are value objects of the asset (collateral.asset_valuations). Assets never
-- valued by the date are left out; ties on one date and basis go to the most
-- recently recorded row.
SELECT asset_id, asset_name, asset_class, valuation_date, amount, currency,
       basis, provenance
FROM (
    SELECT DISTINCT ON (a.id, av.basis)
        a.id AS asset_id,
        a.name AS asset_name,
        a.asset_class,
        av.valuation_date,
        av.amount::text AS amount,
        av.currency,
        av.basis,
        av.provenance
    FROM collateral.asset a
    JOIN collateral.asset_valuations av ON av.asset_id = a.id
    WHERE a.deleted_at IS NULL
      AND a.structure_id = :structure
      AND av.valuation_date <= :asOf
    ORDER BY a.id, av.basis, av.valuation_date DESC, av.id DESC
) latest
ORDER BY asset_name, basis
