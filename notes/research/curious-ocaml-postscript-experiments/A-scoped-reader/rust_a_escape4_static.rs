// Escape 4: store the reader in a real global (a thread-local static).
use std::cell::RefCell;
use std::fs::File;
use std::io::{BufRead, BufReader};
fn with_lines<R>(path: &str, consume: impl FnOnce(&mut dyn FnMut() -> Option<String>) -> R) -> R {
    let mut lines = BufReader::new(File::open(path).unwrap()).lines();
    let mut next = || lines.next().map(|r| r.unwrap());
    consume(&mut next)
}
thread_local! {
    static STASH: RefCell<Option<&'static mut dyn FnMut() -> Option<String>>> = RefCell::new(None);
}
fn main() {
    with_lines("three.txt", |next| { STASH.with(|s| *s.borrow_mut() = Some(next)); });
}
