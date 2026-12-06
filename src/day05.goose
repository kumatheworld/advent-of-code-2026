import .aoc.template;
namespace day05;

enum Operator { // I wish I could use function pointers instead
    Append { d: u8 },
    Multiply { d: u8 },
    Divide { d: u8 },
    Replace { d0: u8, d1: u8 },
    Oct,
    Bksp,
}

fn parse_u8(c: u8) -> u8 {
    c.parse_digit(10) as u8
}

fn parse_ops(input: const u8[:]) -> Operator..[>..] {
    var ops: Operator..[>..] = []; // encode each operation in 16 bits
    input.trim().each_split(' ') {
        let s = it[1..it.len - 1];
        ops.push(
            // I can't get match to work: integer constant expected in match pattern, found 'string literal'
            if s.len == 1 {
                Operator.Append { s[0].parse_u8() }
            } else if s[0] == '*' {
                Operator.Multiply { s[1].parse_u8() }
            } else if s[0] == '/' {
                Operator.Divide { s[1].parse_u8() }
            } else if s[1..3] == "->" {
                Operator.Replace { s[0].parse_u8(), s[3].parse_u8() }
            } else if s == "oct" {
                Operator.Oct {}
            } else if s == "bksp" {
                Operator.Bksp {}
            } else {
                abort(str("Unexpected input: ", s));
            },
        );
    }
    return ops;
}

fn press_buttons<F>(results: i64[>..]&, ops: const Operator..[:]) {
    var news: i64[>..] = [];
    for r in results {
        for op in ops {
            let t = match op {
                Append x => 10 * r + x.d,
                Multiply x => r * x.d,
                Divide x => r / x.d,
                Replace x => {
                    var s = str(r);
                    for &c in s {
                        if c.parse_digit(10) == x.d0 {
                            c = x.d1 + '0';
                        }
                    }
                    s.parse_int()
                },
                Oct => {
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
                Bksp => r / 10,
            };
            if F(t) {
                news.push(t);
            }
        }
    }

    // Merge could be faster by sorting news first and merging the arrays in linear time
    results.append(news);
    results.sort();
    results.dedup();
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
