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

fn press_buttons<F>(results: i64[>..]&, ops: const u16[:]) {
    var news: i64[>..] = [];
    for r in results {
        for op in ops {
            let opcode = (op >> 8) as u8;
            let operand = (op & 0xff) as u8;
            let t = match opcode {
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
                    while rr > 0 {
                        o += place * (rr & 7);
                        place *= 10;
                        rr >>= 3;
                    }
                    o
                },
                5 => r / 10,
                _ => abort(str("Unexpected opcode: ", opcode)),
            };
            if F(t) {
                news.push(t);
            }
        }
    }

    // The following is functionally the same as:
    // results.append(news);
    // results.sort();
    // results.dedup();
    news.sort();
    news.dedup();
    let rc: i64[>..] = results.copy();
    results.clear();
    var i = 0;
    var j = 0;
    var u = -1;
    for _ in rc.len + news.len {
        let v = min(rc[i], news[j]);
        if u < v {
            results.push(v);
            u = v;
        }
        if rc[i] < news[j] {
            i++;
        } else if rc[i] == news[j] {
            i++;
            j++;
        } else if rc[i] > news[j] {
            j++;
        }
        if i == rc.len {
            results.append(news[j..]);
            break;
        }
        if j == news.len {
            results.append(rc[i..]);
            break;
        }
    }
}

fn part1(input: const u8[:]) -> u8[>..] {
    let ops = parse_ops(input);
    var results: i64[>..] = [0];
    const reps = 3;
    for x in reps {
        results.press_buttons(ops) { true };
    }
    return results.sum().str();
}

fn part2(input: const u8[:]) -> u8[>..] {
    let ops = parse_ops(input);
    var results: i64[>..] = [0];
    var rl = 0;
    while results.len > rl {
        rl = results.len;
        results.press_buttons(ops) { it < 10000 };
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
