import .aoc.template;
namespace day05;

fn parse_ops(input: const u8[:]) -> u16[>..] {
    var ops: u16[>..] = []; // encode each operation in 16 bits
    input.trim().each_split(' ') {
        let s = it[1..it.len - 1];
        ops.push(
            // I can't get match to work: integer constant expected in match pattern, found 'string literal'
            if s.len == 1 {
                (0 << 8) + s[0].parse_digit(10) as u16
            } else if s[0] == '*' {
                (1 << 8) + s[1].parse_digit(10) as u16
            } else if s[0] == '/' {
                (2 << 8) + s[1].parse_digit(10) as u16
            } else if s[1..3] == "->" {
                (3 << 8) + (s[0].parse_digit(10) as u16 << 4) + s[3].parse_digit(10) as u16
            } else if s == "oct" {
                4 << 8
            } else if s == "bksp" {
                5 << 8
            } else {
                abort(str("Unexpected input: ", s));
            },
        );
    }
    return ops;
}

fn press_buttons(results: const i64[>..]&, ops: const u16[:]) -> i64[>..] {
    var news: i64[>..] = [];
    for r in results {
        for op in ops {
            let opcode = (op >> 8) as u8;
            let operand = (op & 0xff) as u8;
            news.push(
                match opcode {
                    0 => 10 * r + operand,
                    1 => r * operand,
                    2 => r / operand,
                    3 => {
                        let op1 = operand >> 4;
                        let op2 = operand & 0xf;
                        var s = str(r);
                        for &c in s {
                            if c.parse_digit(10) == op1 {
                                c = op2 + '0';
                            }
                        }
                        s.parse_int()
                    },
                    4 => {
                        var rr = r;
                        var place = 1;
                        var o = 0;
                        loop {
                            let masked = rr & 7;
                            o += place * masked;
                            rr >>= 3;
                            if rr == 0 {
                                break;
                            }
                            place *= 10;
                        }
                        o
                    },
                    5 => r / 10,
                    _ => abort(str("Unexpected opcode: ", opcode)),
                },
            );
        }
    }
    return news;
}

fn merge(results: i64[>..]&, news: i64[:]) {
    results.append(news);
    results.sort();
    results.dedup();
}

fn part1(input: const u8[:]) -> u8[>..] {
    let ops = parse_ops(input);
    var results: i64[>..] = [0];
    const reps = 3;
    for x in reps {
        let news = results.press_buttons(ops);
        results.merge(news);
    }
    return results.sum().str();
}

fn part2(input: const u8[:]) -> u8[>..] {
    let ops = parse_ops(input);
    var results: i64[>..] = [0];
    loop {
        let results_len = results.len;
        let news = results.press_buttons(ops).filter() { it < 10000 };
        results.merge(news);
        if results.len == results_len {
            break
        }
    }
    return results.sum().str();
}

// Checks against the examples in data/examples/05-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(5, 1);
    t.check("part 1, example 1", part1(example), "4268");
    t.check("part 2, example 1", part2(example), "35332647");
}
