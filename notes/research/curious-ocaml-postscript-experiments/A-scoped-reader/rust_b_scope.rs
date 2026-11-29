// Early termination, panic, and moving the reader out of a function.
include!("rust_b_noisy.rs");
fn first_lines(n: usize) -> Vec<String> {
    open("first_lines").lines().take(n).map(|l| l.unwrap()).collect()
}
fn reader_after_first() -> std::io::Lines<BufReader<Noisy>> {
    let mut lines = open("moved");
    let mut s = String::new();
    lines.read_line(&mut s).unwrap();
    lines.lines()   // the reader leaves the function, the file with it
}
fn main() {
    make_file();
    println!("(a) early termination");
    let two = first_lines(2);
    println!("  read: {:?}", two);
    println!("(b) consumer panics");
    let r = std::panic::catch_unwind(|| {
        let mut lines = open("panic").lines();
        lines.next();
        panic!("consumer gave up");
    });
    println!("  catch_unwind is_err = {}", r.is_err());
    println!("(c) reader moved out of the function that opened it");
    let mut rest = reader_after_first();
    println!("  later read: {:?}", rest.next().map(|l| l.unwrap()));
    drop(rest);
    println!("  after drop(rest)");
}
