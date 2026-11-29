use std::fs::File;
use std::io::{BufRead, BufReader, Lines};

fn escaped<'a>() -> Lines<BufReader<&'a File>> {
    let file = File::open("three.txt").unwrap();
    BufReader::new(&file).lines()
}

fn main() { let _ = escaped(); }
