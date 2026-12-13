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

fn parse_coordinates(s: const u8[:]) -> v2 {
    let x, y, ok = split_once(s, ',');
    assert(ok);
    v2 { x.parse_int() as coord, y.parse_int() as coord }
}

recursive fn find<T>(vs: T[>..]&, v: T) -> T? {
    let parent .= vs[v];
    if parent != v {
        let pp = vs.find(parent);
        guard (pp != null); // Why is this necessary?
        parent = pp;
    }
    parent
}

fn root<T>(vs: T[>..]&, v: T) -> T { // Basically unwraps find()
    let r = vs.find(v);
    if r == null { abort(str("Root not found: ", v)) }
    r
}

fn union<T>(vs: T[>..]&, u: T, v: T) {
    let ru = vs.find(u);
    let rv = vs.find(v);
    guard ru != rv && ru != null && rv != null;
    ru = rv;
}

fn unite(vs: vid[>..]&, uu: vid[2], vv: vid[2]) -> bool {
    if uu[0] == vv[0] {
        vs.union(uu[1], vv[1]);
    } else if uu[1] == vv[1] {
        vs.union(uu[0], vv[0]);
    } else {
        return false;
    }
    true
}

fn unite_cross(vs: vid[>..]&, uu: vid[2], vv: vid[2]) -> bool {
    if uu[0] == vv[0] {
        vs.union(uu[1], vv[1]);
    } else if uu[0] == vv[1] {
        vs.union(uu[1], vv[0]);
    } else if uu[1] == vv[0] {
        vs.union(uu[0], vv[1]);
    } else if uu[1] == vv[1] {
        vs.union(uu[0], vv[0]);
    } else {
        return false;
    }
    true
}

fn test_unique(dups: const Instruction[:]&, inst: const Instruction, i: i64, vs: vid[>..]&) -> bool {
    for jnst, j in dups[i + 1..] {
        if match inst {
            Linear z => {
                match jnst {
                    Linear w => {
                        z.a == w.a && (match z.a {
                            -1 => { z.b == w.b && vs.unite_cross([z.u, z.v], [w.u, w.v]) },
                            1 => { z.b == w.b && vs.unite([z.u, z.v], [w.u, w.v]) || z.b == -w.b && vs.unite([z.u, z.v], [w.v, w.u]) },
                            2 => { z.b == w.b && vs.unite([z.u, z.v], [w.u, w.v]) },
                            _ => { abort(str("Invalid instruction: ", inst)) },
                        })
                    },
                    _ => { false },
                }
            },
            Mid z => {
                match jnst {
                    Mid w => {
                        z.u == w.u && vs.unite_cross([z.v, z.w], [w.v, w.w]) ||
                        z.v == w.v && vs.unite([z.u, z.w], [w.u, w.w]) ||
                        z.w == w.w && vs.unite([z.u, z.v], [w.u, w.v]) ||
                        z.v == w.w && z.w == w.v && ({ vs.union(z.u, w.u); true })
                    },
                    _ => { false },
                }
            },
        } {
            return false;
        }
    }
    true
}

fn process_duplicates(insts: Instruction[>..<]&, dups: const Instruction[:], vs: vid[>..]&) {
    for inst, i in dups {
        if dups.test_unique(inst, i, vs) {
            insts.push(inst);
        }
    }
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
        // Represent each vertex as its root and classify each instructions
        var linear_neg1s: Instruction[>..] = [];
        var linear_1s:    Instruction[>..] = [];
        var linear_2s:    Instruction[>..] = [];
        var mids:         Instruction[>..] = [];
        for &inst in insts {
            match inst {
                Linear z => {
                    inst = Instruction.Linear { vs.root(z.u), z.a, vs.root(z.v), z.b };
                    match z.a {
                        -1 => { linear_neg1s.push(inst); },
                        1 => { linear_1s.push(inst); },
                        2 => { linear_2s.push(inst); },
                        _ => { abort(str("Invalid instruction: ", inst)); },
                    }
                },
                Mid z => {
                    inst = Instruction.Mid { vs.root(z.u), vs.root(z.v), vs.root(z.w) };
                    mids.push(inst);
                },
            }
        }

        // Identify essentially same vertices
        insts.clear();
        // Chained relations should also be considered, for instance:
        // u=v+b1, v=w+b2, t=w+(b1+b2) should conclude u=t
        insts.process_duplicates(linear_neg1s, vs);
        insts.process_duplicates(linear_1s, vs);
        insts.process_duplicates(linear_2s, vs);
        // For mids, we would need a triply nested loop if there is a triplet of identical points
        insts.process_duplicates(mids, vs);

        // Resolve instructions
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

        // Make sure the parents get coordinates
        for vc, v in v2c {
            guard vc != none;
            v2c[vs[v]] = vc;
        }

        // Return the coordinates of the target if resolved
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
    let example1 = aoc::read_example(7, 1);
    t.check("part 1, example 1", part1(example1), "10185,13797");
}
