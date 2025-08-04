use std::io::{BufRead, BufReader, Read};

fn read_line<R: BufRead>(buf: &mut String, stream: &mut R) {
    buf.clear();
    let res = stream.read_line(buf);
    match res {
        Ok(0) => panic!("Stream ended unexpected."),
        Err(_) => panic!("Couldn't read line."),
        _ => {}
    }
}

pub fn parse_result<R: Read>(stream: R) -> Vec<i32> {
    let mut stream = BufReader::new(stream);

    let mut buf = String::new();

    let mut res: Vec<i32>;
    loop {
        read_line(&mut buf, &mut stream);
        if buf.trim().starts_with('v') {
            res = buf
                .trim()
                .split(' ')
                .skip(1)
                .map(|n| {
                    n.parse().expect(&format!("Couldn't parse number: '{}'", n))
                })
                .collect();
            assert_eq!(Some(0), res.pop());
            break;
        } else {
            continue;
        }
    }
    res
}
