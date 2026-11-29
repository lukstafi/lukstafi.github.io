// std::mem::forget is safe and skips the destructor.
include!("rust_b_noisy.rs");
fn main() {
    make_file();
    {
        let mut lines = open("forgotten").lines();
        println!("  read: {:?}", lines.next().map(|l| l.unwrap()));
        std::mem::forget(lines);
    }
    println!("  scope left after mem::forget");
}
