import dictionary;
import vec;
import .aoc.template;
namespace day07;

type coord = i32;
type v2 = vec2<coord>;
enum Instruction {
    From { p: const u8[:], d: v2, q: const u8[:] },
    Between { p: const u8[:], q: const u8[:], r: const u8[:] },
}

fn parse_coordinates(s: const u8[:]) -> v2 {
    let x, y, ok = split_once(s, ',');
    guard ok else { abort(str("Failed to parse coordinates: ", s)) };
    v2 { x.parse_int() as coord, y.parse_int() as coord }
}

fn part1(input: const u8[:]) -> u8[>..] {
    const shovel = "SHOVEL";
    var s2c = dictionary<const u8[:], v2> {};
    var insts: Instruction[>..<] = [];

    input.trim().each_split('\n') {
        let line = it.trim().split(' ');
        let p = line[0];
        match line[2][0] {
            'a' => { s2c.insert(p, parse_coordinates(line[3])); },
            '+', '-' => { insts.push(Instruction.From { p, parse_coordinates(line[2]), line[4] }); },
            'b' => { insts.push(Instruction.Between { p, line[3], line[5] }); },
            _ => { abort(str("Unexpected input: ", it)) },
        }
    }

    loop {
        var i = 0;
        for _ in insts.len {
            match insts[i] {
                From z => {
                    let qc = s2c.get(z.q);
                    if qc == null {
                        i++;
                        continue;
                    }
                    s2c.insert(z.p, z.d + qc);
                    insts.remove_at(i);
                },
                Between z => {
                    let qc = s2c.get(z.q);
                    let rc = s2c.get(z.r);
                    if qc == null || rc == null { // Could be reduced when one of them is not null
                        i++;
                        continue;
                    }
                    s2c.insert(z.p, (qc + rc) / 2);
                    insts.remove_at(i)
                },
            }
        }

        let xy = s2c.get(shovel);
        if xy != null {
            return str(xy.x, ",", xy.y);
        }
    }

    "No way"
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/07-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(7, 1);
    t.check("part 1, example 1", part1(example), "10185,13797");
    t.check("part 2, example 1", part2(example), "");
}
