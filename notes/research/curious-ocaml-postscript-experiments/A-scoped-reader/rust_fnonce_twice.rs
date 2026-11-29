// An FnOnce continuation called twice.
fn handler(k: impl FnOnce(i32) -> i32) -> i32 {
    k(1) + k(2)
}
fn main() {
    let s = String::from("captured");
    println!("{}", handler(move |x| { drop(s); x }));
}
