// First version of escape 4, kept for its error: a static Mutex demands
// Send before lifetimes are even considered.
use std::fs::File;
use std::io::{BufRead, BufReader};
use std::sync::Mutex;
fn with_lines<R>(path: &str, consume: impl FnOnce(&mut dyn FnMut() -> Option<String>) -> R) -> R {
    let mut lines = BufReader::new(File::open(path).unwrap()).lines();
    let mut next = || lines.next().map(|r| r.unwrap());
    consume(&mut next)
}
static STASH: Mutex<Option<&'static mut (dyn FnMut() -> Option<String> + Send)>> = Mutex::new(None);
fn main() {
    with_lines("three.txt", |next| { *STASH.lock().unwrap() = Some(next); });
}
