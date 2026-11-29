// Idiomatic Rust, no with_lines: the file is a value closed by Drop.
// Shared by the rust_b_* programs through `include!`.
use std::fs::File;
use std::io::{BufRead, BufReader, Write};
pub struct Noisy(pub File, pub &'static str);
impl Drop for Noisy {
    fn drop(&mut self) { println!("  [{}: file closed]", self.1); }
}
impl std::io::Read for Noisy {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> { self.0.read(buf) }
}
pub fn open(tag: &'static str) -> BufReader<Noisy> {
    BufReader::new(Noisy(File::open("three.txt").unwrap(), tag))
}
pub fn make_file() {
    File::create("three.txt").unwrap().write_all(b"first\nsecond\nthird\n").unwrap();
}
