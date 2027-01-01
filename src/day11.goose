import .aoc.template;
namespace day11;

const year = 2026;

fn process_instruction(acc: i64&, words: const u8[:][:]) {
    match words[3][0] {
        '+' => { acc += words[4].parse_int(); },
        '-' => { acc = words[2].parse_int() - acc; },
        _ => { abort(str("Unexpected instruction: ", words)) },
    }
}

fn part1(input: const u8[:]) -> u8[>..] {
    var acc = year;
    input.trim().each_split('\n') {
        let words = it.words();
        match words.len {
            5 => { process_instruction(acc, words); },
            9 => { match words[7][0] {
                '<' => { if acc < words[8].parse_int() { acc.process_instruction(words); } },
                '>' => { if acc > words[8].parse_int() { acc.process_instruction(words); } },
                _ => { abort(str("Unexpected conditional expression: ", it)) },
            } },
            _ => { abort(str("Unexpected expression: ", it)) },
        }
    }
    str(acc)
}

struct interval { start: i64, end: i64 }

fn process_instruction(itvs: interval[:], words: const u8[:][:]) {
    match words[3][0] {
        '+' => {
            let x = words[4].parse_int();
            for &itv in itvs {
                itv = interval { itv.start - x, itv.end - x };
            }
        },
        '-' => {
            let x = words[2].parse_int();
            for &itv in itvs {
                itv = interval { x - itv.end + 1, x - itv.start + 1 };
            }
            itvs.reverse();
        },
        _ => { abort(str("Unexpected instruction: ", words)) },
    }
}

fn part2(input: const u8[:]) -> u8[>..] {
    var itvs: interval[>..] = [interval { year, year + 1 }];
    let expressions = input.trim().split('\n');
    for k in expressions.len {
        let words = expressions[expressions.len - k - 1].words();
        match words.len {
            5 => { itvs.process_instruction(words); },
            9 => {
                let itvsi: interval[>..] = [];
                let itvsj: interval[>..] = [];
                let x = words[8].parse_int();
                match words[7][0] {
                    '<' => {
                        for &itv in itvs { // Could be a binary search
                            if itv.start >= x {
                                itvsi.push(itv);
                            } else if itv.end > x {
                                itvsi.push(interval { x, itv.end });
                            }
                        }
                        itvs.process_instruction(words);
                        for &itv in itvs {
                            if itv.end <= x {
                                itvsj.push(itv);
                            } else if itv.start < x {
                                itvsj.push(interval { itv.start, x });
                            }
                        }
                    },
                    '>' => {
                        for &itv in itvs {
                            if itv.end <= x + 1 {
                                itvsi.push(itv);
                            } else if itv.start <= x {
                                itvsi.push(interval { itv.start, x + 1 });
                            }
                        }
                        itvs.process_instruction(words);
                        for &itv in itvs {
                            if itv.start > x {
                                itvsj.push(itv);
                            } else if itv.end > x + 1 {
                                itvsj.push(interval { x + 1, itv.end });
                            }
                        }
                    },
                    _ => { abort(str("Unexpected conditional expression: ", words)) },
                }
                itvs.clear();
                var i = 0;
                var j = 0;
                while i < itvsi.len || j < itvsj.len {
                    if i == itvsi.len {
                        itvs.push(itvsj[j]);
                        j++;
                    } else if j == itvsj.len {
                        itvs.push(itvsi[i]);
                        i++;
                    } else {
                        let ii = itvsi[i];
                        let ij = itvsj[j];
                        if ii.end < ij.start {
                            itvs.push(ii);
                            i++;
                        } else {
                            if ij.end < ii.start {
                                itvs.push(ij);
                                j++;
                            } else {
                                itvs.push(interval { min(ii.start, ij.start), max(ii.end, ij.end) });
                                i++;
                                j++;
                            }
                        }
                    }
                }
            },
            _ => { abort(str("Unexpected expression: ", words)) },
        }
    }
    str(itvs.fold(0) { acc, itv => acc + itv.end - itv.start })
}

// Checks against the examples in data/examples/11-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(11, 1);
    t.check("part 1, example 1", part1(example1), "3545");
    t.check("part 2, example 1", part2(example1), "40");
}
