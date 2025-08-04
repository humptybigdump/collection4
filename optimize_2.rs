use super::*;
use crate::util::{split_on_change, split_on_change_mut};

/// assumes clause var are sorted
fn clauses_differ_in_one_var(c1: &Clause, c2: &Clause) -> Option<Clause> {
    if c1.len() != c2.len() {
        return None;
    }

    let mut differ = None;

    for (i, (v1, v2)) in c1.iter().zip(c2.iter()).enumerate() {
        if v1.abs() != v2.abs() {
            return None;
        } else if -*v1 == *v2 {
            if let Some(_) = differ {
                return None;
            } else {
                differ = Some(i);
            }
        }
    }

    if let Some(differ) = differ {
        Some(
            c1.iter()
                .enumerate()
                .filter(|(i, _)| *i != differ)
                .map(|(_, v)| *v)
                .collect::<Vec<_>>()
                .into_boxed_slice(),
        )
    } else {
        return None;
    }
}

//TODO: rewrite
fn quine_mcclusky(input: Vec<Clause>) -> Vec<Clause> {
    let mut input = input;
    let mut result = Vec::new();

    for c in input.iter_mut() {
        c.sort_by_key(|v| v.abs());
    }

    let positive_vars = |c: &Clause| -> usize { c.iter().filter(|v| **v > 0).count() };
    let amount_vars = |c: &Clause| -> usize { c.len() };

    input.sort_by_key(amount_vars);
    let mut clauses = split_on_change(&input, amount_vars)
        .map(|s| s.to_owned())
        .collect::<Vec<Vec<_>>>();

    let mut from_idx = 0;
    let mut to_idx = 1;
    loop {
        if clauses.len() <= to_idx {
            clauses.resize_with(to_idx + 1, Default::default);
        }
        let clauses_len = clauses.len();

        let mut iter = clauses.iter_mut().skip(dbg!(from_idx));
        let from: &mut Vec<Clause> = iter.next().unwrap();
        let to: &mut Vec<Clause> = iter.next().unwrap();
        dbg!(&from, &to);

        from.sort_by_cached_key(positive_vars);

        let mut marked = vec![false; from.len()];
        let splits = split_on_change(&from, positive_vars);
        let mut marked_splits =
            split_on_change_mut(&mut marked, |i, _| positive_vars(&from[i]))
                .collect::<Vec<_>>();

        for (idx, (prev, next)) in splits.clone().zip(splits.skip(1)).enumerate() {
            for (prev_idx, c1) in prev.iter().enumerate() {
                for (next_idx, c2) in next.iter().enumerate() {
                    if let Some(c) = clauses_differ_in_one_var(dbg!(c1), dbg!(c2)) {
                        //Not checking for duplicates in ´to´.
                        //Replace to and from with HashSets?
                        //But then I can no longer use split_on_change_mut iterator.
                        if !c.is_empty() {
                            to.push(dbg!(c));
                        }
                        marked_splits[idx][prev_idx] = true;
                        marked_splits[idx + 1][next_idx] = true;
                    }
                }
            }
        }

        result.extend(
            from.iter()
                .zip(marked)
                .filter(|(_, m)| !*m)
                .map(|(c, _)| c)
                .cloned(),
        );

        if to_idx == clauses_len - 1 && to.is_empty() {
            break;
        }

        from_idx += 1;
        to_idx += 1;
    }

    result.sort();
    result.dedup();
    result
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn quine_mcclusky_test() {
        let input = vec![clause!(1, 2, 3), clause!(1, 2, -3)];
        assert_eq!(vec![clause!(1, 2)], quine_mcclusky(input));

        let input = vec![
            clause!(-1, 2, 3),
            clause!(-1, 2, -3),
            clause!(1, 2, 3),
            clause!(1, 2, -3),
        ];
        assert_eq!(vec![clause!(2)], quine_mcclusky(input));

        let input = vec![
            clause!(-1, 2, 3),
            clause!(-1, 2, -3),
            clause!(1, 2, 3),
            clause!(1, 2, -3),
            clause!(-1, -2, 3),
            clause!(-1, -2, -3),
            clause!(1, -2, 3),
            clause!(1, -2, -3),
        ];
        assert_eq!(Vec::<Clause>::new(), quine_mcclusky(input));
    }

    #[test]
    fn quine_mcclusky_2bit_equality_test() {
        let input = vec![
            //      b1 b0 a1 a0
            clause!(1, 2, 3, -4),
            clause!(1, 2, -3, 4),
            clause!(1, 2, -3, -4),
            clause!(1, -2, 3, 4),
            clause!(1, -2, -3, 4),
            clause!(1, -2, -3, -4),
            clause!(-1, 2, 3, 4),
            clause!(-1, 2, 3, -4),
            clause!(-1, 2, -3, -4),
            clause!(-1, -2, 3, 4),
            clause!(-1, -2, 3, -4),
            clause!(-1, -2, -3, 4),
        ];
        let expected: HashSet<_> = vec![
            clause!(-1, 3),
            clause!(1, -3),
            clause!(-2, 4),
            clause!(2, -4),
        ].into_iter().collect();
        let result: HashSet<_> = quine_mcclusky(input).into_iter().collect();
        assert_eq!(expected, result);
    }

    #[test]
    fn clauses_differ_test() {
        assert_eq!(
            clauses_differ_in_one_var(&clause!(1, 2, 3), &clause!(1, -2, 3)),
            Some(clause!(1, 3))
        );
        assert_eq!(
            clauses_differ_in_one_var(&clause!(1, 2, 3), &clause!(1, 2, -3)),
            Some(clause!(1, 2))
        );
        assert_eq!(
            clauses_differ_in_one_var(&clause!(1, 2), &clause!(1, -2, 3)),
            None
        );
        assert_eq!(
            clauses_differ_in_one_var(&clause!(-1, 2, 3), &clause!(1, -2, 3)),
            None
        );
        assert_eq!(
            clauses_differ_in_one_var(&clause!(-1, -2, -3), &clause!(-1, -2, 3)),
            Some(clause!(-1, -2))
        );
    }
}
