import dictionary;
import vec;
import mat;
import .aoc.template;
namespace day06;

const deg_max = 4;
const none = -1;

type vertex = i16;
type vertices = vertex[..deg_max];
type graph = dictionary<vertex, vertices>;
type coord = i8;
type v2 = vec2<coord>;

struct AdjList { u: vertex, vs: vertices }

fn create_graph(input: const u8[:]) -> graph {
    var g = graph {};
    input.trim().each_split('\n') {
        let us, vss, ok = it.trim().split_once('-');
        guard ok else { abort(str("Invalid input: ", it)) };
        let u = us.parse_int(10) as vertex;
        vss.each_split(',') {
            let v = it.parse_int(10) as vertex;
            g.update(u, []) { it.push(v) };
            g.update(v, []) { it.push(u) };
        }
    }
    g
}

fn remove_vertex(vs: vertices&, v: vertex) { // No direct removal?
    let i = vs.find_index() { it == v };
    if i == -1 {
        abort(str("Vertex not found: ", v));
    }
    vs.remove_at(i)
}

fn part1(input: const u8[:]) -> u8[>..] {
    var g = create_graph(input);
    loop {
        var als: AdjList[>..] = [];
        g.each() { u, vs =>
            if vs.len < 3 {
                als.push(AdjList { u, vs });
            }
        }
        if als.len == 1 {
            return als[0].u.str();
        }
        for al in als {
            g.remove(al.u);
            for v in al.vs {
                let ws = g.get(v);
                assert(ws != null);
                ws.remove_vertex(al.u);
            }
        }
    }
}

fn part2(input: const u8[:]) -> u8[>..] {
    var g = create_graph(input);
    // Can we unify the following?
    let q123 = match g.count {
        9 => [v2 { 11, 20 }, v2 { 10, 22 }, v2 { 12, 20 }],
        _ => [v2 { 47, 30 }, v2 { 29, 59 }, v2 { 56, 35 }],
    };
    let v2026 = match g.count {
        9 => 7,
        _ => 2026,
    };
    var p123 = [v2 { -1, -1 }; 3];
    var p2026 = v2 { -1, -1 };
    let size = g.count.isqrt() as coord;

    fn tip() -> vertex {
        g.each() { u, vs =>
            if vs.len == 2 {
                return u;
            }
        }
        abort("wrong graph");
    }
    var us: vertex[>..<] = [tip()];
    var p = v2 { 0, 0 };
    for i in 2 * size - 1 { // BFS diagonally
        var vs: vertex[>..] = [];
        var vp: vertex      = -1;
        for u, j in us {
            match u {
                1 => { p123[0] = p; },
                2 => { p123[1] = p; },
                3 => { p123[2] = p; },
                _ => { if (u == v2026) { p2026 = p; } },
            }
            p += v2 { -1, 1 };

            let vsj = g.get(u);
            guard vsj != null;

            // Find next vertices in order
            if j == 0 && i < 2 * size - 2 {
                if i > 0 {
                    if i < size - 1 {
                        let vs1 = g.get(us[1]);
                        guard vs1 != null;
                        if vs1.contains(vsj[0]) {
                            vsj.swap_at(0, 1);
                        }
                        vp = vsj[1];
                    } else {
                        vp = vsj[0];
                    }
                } else {
                    vp = vsj[0];
                }
                vs.append(vsj);
            }
            if j > 0 && p.y < size {
                if vsj[1] == vp {
                    vsj.swap_at(0, 1);
                }
                vp = vsj[1];
                vs.push(vp);
            }

            for v in vsj {
                let ws = g.get(v);
                guard ws != null;
                ws.remove_vertex(u);
            }
        }

        p = if p.y == size { v2 { size - 1, p.x + 2 } } else { v2 { p.y, 0 } };
        us = vs.copy();
    }

    const orthonormal_integer_matrices = [
        [v2 { 1, 0 }, v2 { 0, 1 }],
        [v2 { -1, 0 }, v2 { 0, 1 }],
        [v2 { 1, 0 }, v2 { 0, -1 }],
        [v2 { -1, 0 }, v2 { 0, -1 }],
        [v2 { 0, 1 }, v2 { 1, 0 }],
        [v2 { 0, -1 }, v2 { 1, 0 }],
        [v2 { 0, 1 }, v2 { -1, 0 }],
        [v2 { 0, -1 }, v2 { -1, 0 }],
    ];
    for m in orthonormal_integer_matrices {
        // Want matrix-matrix multiplication
        let diff0 = q123[0] - m.mul(p123[0]);
        if diff0 == q123[1] - m.mul(p123[1]) && diff0 == q123[2] - m.mul(p123[2]) {
            let q2026 = m.mul(p2026) + diff0;
            return str(q2026.x, ",", q2026.y);
        }
    }

    "No way"
}

// Checks against the examples in data/examples/06-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(6, 1);
    t.check("part 1, example 1", part1(example1), "6");
    t.check("part 2, example 1", part2(example1), "12,22");
}
