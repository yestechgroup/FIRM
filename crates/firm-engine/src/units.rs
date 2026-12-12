//! The integer core of the distribution primitives.
//!
//! Every amount here is a whole number of minor currency units (cents for
//! USD, yen for JPY) held in a `u128`. Working in integers makes
//! conservation exact by construction and keeps the functions small enough
//! for bounded model checking (ADR-007): the Kani harnesses at the bottom of
//! this file prove the invariants for every input up to a size bound.
//!
//! The functions never panic. Arithmetic that could overflow is checked and
//! reported as [`Overflow`]; slices of unequal length are rejected.

/// An intermediate product did not fit in the integer type. With `u128`
/// and amounts below 2^64 minor units (1.8 × 10^17 dollars in cents) it
/// cannot happen.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct Overflow;

/// An unsigned integer type the core can compute in. The engine uses
/// `u128`; the Kani proofs use `u8`, which runs the same code at a width
/// the solver handles quickly (ADR-007).
pub(crate) trait Units:
    Copy
    + Ord
    + core::ops::Add<Output = Self>
    + core::ops::Sub<Output = Self>
    + core::ops::Div<Output = Self>
    + core::ops::Rem<Output = Self>
{
    /// Zero.
    const ZERO: Self;
    /// One.
    const ONE: Self;
    /// Addition, `None` on overflow.
    fn checked_add(self, other: Self) -> Option<Self>;
    /// Multiplication, `None` on overflow.
    fn checked_mul(self, other: Self) -> Option<Self>;
}

macro_rules! impl_units {
    ($($t:ty),*) => {$(
        impl Units for $t {
            const ZERO: Self = 0;
            const ONE: Self = 1;
            fn checked_add(self, other: Self) -> Option<Self> {
                <$t>::checked_add(self, other)
            }
            fn checked_mul(self, other: Self) -> Option<Self> {
                <$t>::checked_mul(self, other)
            }
        }
    )*};
}

impl_units!(u8, u128);

/// Pays `entitlements` in order until `available` runs out (ADR-004,
/// sequential). Writes each payment to `paid` and returns the residual.
///
/// `paid` must be as long as `entitlements`; if it is not, nothing is paid
/// and the whole amount is returned as residual.
#[cfg_attr(not(kani), allow(dead_code))]
pub(crate) fn sequential<U: Units>(available: U, entitlements: &[U], paid: &mut [U]) -> U {
    if paid.len() != entitlements.len() {
        return available;
    }
    let mut left = available;
    for (out, &entitlement) in paid.iter_mut().zip(entitlements) {
        let pay = entitlement.min(left);
        *out = pay;
        left = left - pay;
    }
    left
}

/// Shares `available` among `entitlements` in proportion to them, without
/// paying anyone more than their entitlement (ADR-004, pro-rata).
///
/// When `available` covers every entitlement, each is paid in full and the
/// surplus is returned as residual. Otherwise each recipient first gets the
/// floor of its exact share, `available × entitlement / total`, and the few
/// minor units left over (fewer than the number of recipients) go one each
/// to the recipients with the largest fractional remainders (the largest
/// remainder method). Ties are broken by `tie_rank`, lowest first: the
/// caller passes each recipient's position in a stable order of keys, so
/// the result does not depend on the order the recipients were listed in.
///
/// `paid` and `tie_rank` must be as long as `entitlements`; if they are
/// not, nothing is paid and the whole amount is returned as residual.
pub(crate) fn pro_rata<U: Units>(
    available: U,
    entitlements: &[U],
    tie_rank: &[usize],
    paid: &mut [U],
) -> Result<U, Overflow> {
    let n = entitlements.len();
    if paid.len() != n || tie_rank.len() != n {
        return Ok(available);
    }
    let mut total = U::ZERO;
    for &entitlement in entitlements {
        total = total.checked_add(entitlement).ok_or(Overflow)?;
    }
    if available >= total {
        paid.copy_from_slice(entitlements);
        return Ok(available - total);
    }
    // Here 0 <= available < total, so total > 0.
    let mut remainders = vec![U::ZERO; n];
    let mut distributed = U::ZERO;
    for i in 0..n {
        let product = available.checked_mul(entitlements[i]).ok_or(Overflow)?;
        paid[i] = product / total;
        remainders[i] = product % total;
        // Σ floor shares <= available, so this cannot overflow.
        distributed = distributed + paid[i];
    }
    // Σ product = available × total, so Σ remainder = (available −
    // distributed) × total and fewer than n units are left over. Every
    // recipient chosen below has a non-zero remainder, so its floor share
    // was strictly below its entitlement and one more unit cannot exceed it.
    let mut left = available - distributed;
    let mut chosen = vec![false; n];
    while left > U::ZERO {
        let mut best: Option<usize> = None;
        for i in 0..n {
            if chosen[i] {
                continue;
            }
            best = match best {
                Some(b)
                    if remainders[b] > remainders[i]
                        || (remainders[b] == remainders[i] && tie_rank[b] <= tie_rank[i]) =>
                {
                    Some(b)
                }
                _ => Some(i),
            };
        }
        let Some(i) = best else { break };
        chosen[i] = true;
        paid[i] = paid[i] + U::ONE;
        left = left - U::ONE;
    }
    Ok(U::ZERO)
}

#[cfg(kani)]
mod proofs {
    //! Bounded proofs of the distribution invariants (ADR-007): three
    //! recipients, amounts below 16, computed in `u8` so that no product
    //! can overflow. Multiplication is what makes SAT-based proofs slow, so
    //! the bound is kept small. The code is the same generic code the engine runs in
    //! `u128`; the property tests cover large values.

    use super::*;

    const N: usize = 3;

    fn any_amount() -> u8 {
        kani::any_where(|x: &u8| *x < 16)
    }

    fn any_amounts() -> (u8, [u8; N]) {
        let available = any_amount();
        let entitlements = [any_amount(), any_amount(), any_amount()];
        (available, entitlements)
    }

    /// INV-001, INV-002, INV-003, INV-004 for `sequential`.
    #[kani::proof]
    #[kani::unwind(4)]
    fn sequential_invariants() {
        let (available, entitlements) = any_amounts();
        let mut paid = [0u8; N];
        let residual = sequential(available, &entitlements, &mut paid);
        // INV-001 conservation.
        assert_eq!(paid.iter().sum::<u8>() + residual, available);
        for i in 0..N {
            // INV-003 no recipient above its entitlement.
            assert!(paid[i] <= entitlements[i]);
            // INV-004 priority: nobody later is paid while i is short.
            if paid[i] < entitlements[i] {
                for j in i + 1..N {
                    assert_eq!(paid[j], 0);
                }
                assert_eq!(residual, 0);
            }
        }
    }

    /// INV-001, INV-003, INV-005 for `pro_rata`, and the residual rule.
    #[kani::proof]
    #[kani::unwind(4)]
    fn pro_rata_invariants() {
        let (available, entitlements) = any_amounts();
        let tie_rank: [usize; N] = [kani::any(), kani::any(), kani::any()];
        let mut paid = [0u8; N];
        let residual = pro_rata(available, &entitlements, &tie_rank, &mut paid).unwrap();
        let total: u8 = entitlements.iter().sum();
        // INV-001 conservation.
        assert_eq!(paid.iter().sum::<u8>() + residual, available);
        // Residual only once everyone is paid in full.
        if residual > 0 {
            assert_eq!(paid, entitlements);
        }
        for i in 0..N {
            // INV-003 no recipient above its entitlement.
            assert!(paid[i] <= entitlements[i]);
            // INV-005 quota: within one unit of the exact share.
            if available < total {
                let exact_floor = available * entitlements[i] / total;
                assert!(paid[i] == exact_floor || paid[i] == exact_floor + 1);
            }
        }
    }
}
