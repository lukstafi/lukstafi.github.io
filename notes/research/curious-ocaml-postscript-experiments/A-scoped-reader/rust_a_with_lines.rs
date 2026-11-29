// Direct translation of the book's with_lines: the consumer receives a
// reader `next` by mutable reference.
use std::fs::File;
use std::io::{BufRead, BufReader, Write};

// A file wrapper whose Drop prints, to show when the file is closed.
struct Noisy(File);
impl Drop for Noisy {
    fn drop(&mut self) { println!("  [file closed]"); }
}
impl std::io::Read for Noisy {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> { self.0.read(buf) }
}

fn with_lines<R>(path: &str, consume: impl FnOnce(&mut dyn FnMut() -> Option<String>) -> R) -> R {
    let mut lines = BufReader::new(Noisy(File::open(path).unwrap())).lines();
    let mut next = || lines.next().map(|r| r.unwrap());
    consume(&mut next)
}

fn main() {
    File::create("three.txt").unwrap().write_all(b"first\nsecond\nthird\n").unwrap();
    println!("(a) early termination");
    let two = with_lines("three.txt", |next| vec![next(), next()]);
    println!("  read: {:?}", two);
    println!("(b) consumer panics");
    let r = std::panic::catch_unwind(|| {
        with_lines("three.txt", |next| { next(); panic!("consumer gave up") })
    });
    println!("  catch_unwind returned is_err = {}", r.is_err());
}
