fn main() {
    let n: i32 = std::env::args().nth(1).unwrap_or("30".into()).parse().unwrap();
    println!("{}", gba_emu::emu_selftest(n));
}
