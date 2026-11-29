// Escape 1: the consumer returns the reader.
use std::fs::File;
use std::io::{BufRead, BufReader};
fn with_lines<R>(path: &str, consume: impl FnOnce(&mut dyn FnMut() -> Option<String>) -> R) -> R {
    let mut lines = BufReader::new(File::open(path).unwrap()).lines();
    let mut next = || lines.next().map(|r| r.unwrap());
    consume(&mut next)
}
fn main() {
    let escaped = with_lines("three.txt", |next| next);
    println!("{:?}", escaped());
}
