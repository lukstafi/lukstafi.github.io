use std::fs::File;
use std::io::{BufRead, BufReader};

fn first_lines(n: usize, path: &str) -> std::io::Result<Vec<String>> {
    BufReader::new(File::open(path)?).lines().take(n).collect()
}

fn main() {
    println!("{:?}", first_lines(2, "three.txt"));
}
