// An FnOnce continuation dropped without being called, and one forgotten.
struct Cleanup(&'static str);
impl Drop for Cleanup {
    fn drop(&mut self) { println!("  [{}: cleanup ran]", self.0); }
}
fn ignore_k(_k: impl FnOnce()) {}                      // drops k
fn forget_k(k: impl FnOnce()) { std::mem::forget(k) }  // leaks k
fn main() {
    println!("(1) dropped without being called");
    let c = Cleanup("dropped");
    ignore_k(move || { let _c = c; println!("resumed"); });
    println!("(2) forgotten with mem::forget");
    let c = Cleanup("forgotten");
    forget_k(move || { let _c = c; println!("resumed"); });
    println!("end of main");
}
