-- Design invariants (.ddd DD5, #60) as database CHECK constraints.
--
-- The invariants are declared in the .ddd designs. Under the monolith
-- topology codegraph generated predicate functions for them and answered
-- 409 INVARIANT_VIOLATION; under the Cloudflare Workers topology that rules
-- plane is not generated (codegraph #338: monolith-only). Enforcing them in
-- Postgres covers every Worker, and the generated workers lower a check
-- violation (SQLSTATE 23514) to 422 VALIDATION_ERROR.
--
-- Keep each constraint in step with the invariant it mirrors. Applied after
-- the generated migrations by ops/migrate.sh; idempotent.

SET client_min_messages = warning;

-- model/collateral/collateral.ddd, Asset:
--   invariant realisationCost == null || realisationCurrency != null;
ALTER TABLE collateral.asset
    DROP CONSTRAINT IF EXISTS asset_realisation_cost_has_currency,
    ADD CONSTRAINT asset_realisation_cost_has_currency
        CHECK (realisation_cost IS NULL OR realisation_currency IS NOT NULL);

-- model/security_interests/security_interests.ddd, SecurityInterest:
--   invariant maximumSecuredAmount == null || currency != null;
ALTER TABLE security_interests.security_interest
    DROP CONSTRAINT IF EXISTS security_interest_maximum_secured_amount_has_currency,
    ADD CONSTRAINT security_interest_maximum_secured_amount_has_currency
        CHECK (maximum_secured_amount IS NULL OR currency IS NOT NULL);

-- model/credit_support/credit_support.ddd, Guarantee:
--   invariant cap == null || currency != null;
ALTER TABLE credit_support.guarantee
    DROP CONSTRAINT IF EXISTS guarantee_cap_has_currency,
    ADD CONSTRAINT guarantee_cap_has_currency
        CHECK (cap IS NULL OR currency IS NOT NULL);

-- model/credit_support/credit_support.ddd, CreditSupport:
--   invariant amount == null || currency != null;
ALTER TABLE credit_support.credit_support
    DROP CONSTRAINT IF EXISTS credit_support_amount_has_currency,
    ADD CONSTRAINT credit_support_amount_has_currency
        CHECK (amount IS NULL OR currency IS NOT NULL);
