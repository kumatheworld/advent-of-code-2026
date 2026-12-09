import dictionary;
import vec;
import .aoc.template;
namespace day07;

type coord = i32;
type v2 = vec2<coord>;
type vid = i16; // vertex id
const none = v2 { 1 << 30, 1 << 30 };
enum Instruction {
    Linear { u: vid, a: i8, v: vid, b: v2 }, // u=av+b
    Mid { u: vid, v: vid, w: vid }, // u=(v+w)/2
}

// Can be made generic
recursive fn find(vs: vid[>..]&, v: vid) -> vid {
    let parent .= vs[v];
    if parent == v {
        v
    } else {
        parent = vs.find(parent);
        parent
    }
}

// Can be made generic
fn union(vs: vid[>..]&, u: vid, v: vid) {
    let parent = vs.find(u);
    let pp .= vs[parent]; // I don't think this should be necessary
    pp = vs.find(pp);
}

fn parse_coordinates(s: const u8[:]) -> v2 {
    let x, y, ok = split_once(s, ',');
    assert(ok);
    v2 { x.parse_int() as coord, y.parse_int() as coord }
}

fn common(input: const u8[:], target: const u8[:]) -> u8[>..] {
    var n2v = dictionary<const u8[:], vid> {}; // name to vid
    var vs:    vid[>..]          = []; // vid to its parent
    var v2c:   v2[>..]           = []; // vid to coordinates
    var insts: Instruction[>..<] = [];
    var index: vid               = -1;
    var vt = -1; // target vid

    fn get_vid(name: const u8[:]) -> vid {
        let v = n2v.get(name);
        if v == null {
            index++;
            n2v.insert(name, index);
            vs.push(index);
            v2c.push(none);
            if name == target {
                vt = index;
            }
            index
        } else {
            v
        }
    }

    input.trim().each_split('\n') {
        let line = it.trim().split(' ');
        let u = get_vid(line[0]);
        match line[2][0] {
            'a' => {
                v2c[u] = parse_coordinates(line[3]);
            },
            '+', '-' => {
                let xy = parse_coordinates(line[2]);
                let v = get_vid(line[4]);
                if xy.x == 0 && xy.y == 0 { // Can't be xy == v2 {0, 0}?
                    vs.union(u, v);
                } else {
                    insts.push(Instruction.Linear { u, 1, v, xy });
                }
            },
            'b' => {
                let v = get_vid(line[3]);
                let w = get_vid(line[5]);
                insts.push(Instruction.Mid { u, v, w });
            },
            _ => {
                abort(str("Unexpected input: ", it))
            },
        }
    }

    loop {
        var i = 0;
        for _ in insts.len {
            match insts[i] {
                Linear z => {
                    let vc = v2c[z.v];
                    if vc == none { // Can we use match?
                        let uc = v2c[z.u];
                        if uc == none {
                            i++;
                        } else {
                            v2c[z.v] = (uc - z.b) / z.a;
                            insts.remove_at(i);
                        }
                    } else {
                        v2c[z.u] = z.a * vc + z.b;
                        insts.remove_at(i);
                    }
                },
                Mid z => {
                    let wc = v2c[z.w];
                    let vc = v2c[z.v];
                    let uc = v2c[z.u];
                    if wc == none {
                        if vc == none {
                            if uc != none {
                                insts[i] = Instruction.Linear { z.w, -1, z.v, 2 * uc };
                            }
                            i++;
                        } else {
                            if uc == none {
                                insts[i] = Instruction.Linear { z.w, 2, z.u, -vc };
                                i++;
                            } else {
                                v2c[z.w] = 2 * uc - vc;
                                insts.remove_at(i);
                            }
                        }
                    } else {
                        if vc == none {
                            if uc == none {
                                insts[i] = Instruction.Linear { z.v, 2, z.u, -wc };
                                i++;
                            } else {
                                v2c[z.v] = 2 * uc - wc;
                                insts.remove_at(i);
                            }
                        } else {
                            v2c[z.u] = (vc + wc) / 2;
                            insts.remove_at(i);
                        }
                    }
                },
            }
        }

        let xy = v2c[vt];
        if xy != none {
            return str(xy.x, ",", xy.y);
        }
    }

    "No way"
}

fn part1(input: const u8[:]) -> u8[>..] {
    common(input, "SHOVEL")
}

fn part2(input: const u8[:]) -> u8[>..] {
    common(input, "X")
}

// Checks against the examples in data/examples/07-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(7, 1);
    t.check("part 1, example 1", part1(example), "10185,13797");
}
