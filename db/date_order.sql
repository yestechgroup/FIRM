-- Date ordering (#27, #29) as database CHECK constraints: a period never
-- ends before it starts.
--
-- FIRM's end dates are inclusive (the last day a period applies, an expiry
-- date, a discharge date), so a start equal to its end is a one-day period
-- and allowed. Either side may be absent (open-ended).
--
-- codegraph can now store a start/end pair as one Postgres range column
-- (classifier.toml [[composite_ranges]]), which would carry this check
-- itself; its codec is half-open, [start, end), and refuses an end equal to
-- the start, which is not what these inclusive dates mean. Until FIRM decides
-- to move to exclusive ends, the pairs stay two DATE columns checked here.
--
-- A violation (SQLSTATE 23514) is answered as 422 by the workers, naming
-- the constraint. Applied after the generated migrations by ops/migrate.sh;
-- idempotent.

SET client_min_messages = warning;

-- Legal entities: founded before dissolved.
ALTER TABLE entities.legal_entity
    DROP CONSTRAINT IF EXISTS legal_entity_founded_before_dissolved,
    ADD CONSTRAINT legal_entity_founded_before_dissolved
        CHECK (founding_date IS NULL OR dissolution_date IS NULL
               OR founding_date <= dissolution_date);

-- Ownership or control: each interest's and each relationship period's
-- start and end (value objects stored in the owner's child tables).
ALTER TABLE entities.ownership_or_control_interests
    DROP CONSTRAINT IF EXISTS ownership_or_control_interest_period_ordered,
    ADD CONSTRAINT ownership_or_control_interest_period_ordered
        CHECK (start_date IS NULL OR end_date IS NULL OR start_date <= end_date);

ALTER TABLE entities.ownership_or_control_periods
    DROP CONSTRAINT IF EXISTS ownership_or_control_period_ordered,
    ADD CONSTRAINT ownership_or_control_period_ordered
        CHECK (end_date IS NULL OR start_date <= end_date);

-- Obligations: initial exchange (drawdown, issue) before maturity.
ALTER TABLE obligations.financial_obligation
    DROP CONSTRAINT IF EXISTS financial_obligation_issued_before_maturity,
    ADD CONSTRAINT financial_obligation_issued_before_maturity
        CHECK (initial_exchange_date IS NULL OR maturity_date IS NULL
               OR initial_exchange_date <= maturity_date);

-- Holdings: the period the holder held the obligation.
ALTER TABLE obligations.holding
    DROP CONSTRAINT IF EXISTS holding_period_ordered,
    ADD CONSTRAINT holding_period_ordered
        CHECK (effective_from IS NULL OR effective_to IS NULL
               OR effective_from <= effective_to);

-- Security interests: created before discharged.
ALTER TABLE security_interests.security_interest
    DROP CONSTRAINT IF EXISTS security_interest_created_before_discharged,
    ADD CONSTRAINT security_interest_created_before_discharged
        CHECK (creation_date IS NULL OR discharge_date IS NULL
               OR creation_date <= discharge_date);

-- Guarantees and other credit support: effective before expiry.
ALTER TABLE credit_support.guarantee
    DROP CONSTRAINT IF EXISTS guarantee_effective_before_expiry,
    ADD CONSTRAINT guarantee_effective_before_expiry
        CHECK (effective_date IS NULL OR expiry_date IS NULL
               OR effective_date <= expiry_date);

ALTER TABLE credit_support.credit_support
    DROP CONSTRAINT IF EXISTS credit_support_effective_before_expiry,
    ADD CONSTRAINT credit_support_effective_before_expiry
        CHECK (effective_date IS NULL OR expiry_date IS NULL
               OR effective_date <= expiry_date);

-- Intercreditor agreements and priority arrangements: their periods.
ALTER TABLE priority.intercreditor_agreement
    DROP CONSTRAINT IF EXISTS intercreditor_agreement_period_ordered,
    ADD CONSTRAINT intercreditor_agreement_period_ordered
        CHECK (effective_from IS NULL OR effective_to IS NULL
               OR effective_from <= effective_to);

ALTER TABLE priority.priority_arrangement
    DROP CONSTRAINT IF EXISTS priority_arrangement_period_ordered,
    ADD CONSTRAINT priority_arrangement_period_ordered
        CHECK (effective_from IS NULL OR effective_to IS NULL
               OR effective_from <= effective_to);
