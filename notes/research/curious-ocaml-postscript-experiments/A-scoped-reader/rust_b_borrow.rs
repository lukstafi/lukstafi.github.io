// A borrow of the reader cannot outlive the reader.
include!("rust_b_noisy.rs");
fn main() {
    make_file();
    let borrowed;
    {
        let mut reader = open("borrow");
        borrowed = &mut reader;
    }
    let mut s = String::new();
    borrowed.read_line(&mut s).unwrap();
}
