// Chapter 3's aliasing example: two names for one cell, an assignment
// through one and a read through the other, on a single thread.
fn main() {
    let mut cell = 1;
    let a = &cell;
    let b = &mut cell;
    *b = 2;
    assert!(*a == 2);
}
