// Escape 2: the consumer stores the reader in a variable that outlives
// the scope (the analogue of a global ref).
use std::fs::File;
use std::io::{BufRead, BufReader};
fn with_lines<R>(path: &str, consume: impl FnOnce(&mut dyn FnMut() -> Option<String>) -> R) -> R {
    let mut lines = BufReader::new(File::open(path).unwrap()).lines();
    let mut next = || lines.next().map(|r| r.unwrap());
    consume(&mut next)
}
fn main() {
    let mut stash: Option<&mut dyn FnMut() -> Option<String>> = None;
    with_lines("three.txt", |next| { stash = Some(next); });
    if let Some(f) = stash { println!("{:?}", f()); }
}
