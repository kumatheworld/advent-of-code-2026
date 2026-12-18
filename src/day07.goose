import dictionary;
import vec;
import .aoc.template;
namespace day07;

type vid = i32; // vertex id
type scalar = f32; // matrix entry type
type v2 = vec2<scalar>;
type coord = i16;

struct Entry {
    id:  vid,
    val: scalar,
}

fn at(v: const Entry[:], id: vid) -> scalar {
    let i, found = binary_search(v.map() { it.id }, id);
    if found {
        v[i].val
    } else {
        0
    }
}

fn scale(v: const Entry[:], k: scalar) -> Entry[] {
    if k == 0 {
        []
    } else {
        v.map() { Entry { it.id, k * it.val } }
    }
}

fn iscale(v: Entry[>..<]&, k: scalar) {
    if k == 0 {
        v.clear();
    } else {
        for &e in v {
            e.val *= k;
        }
    }
}

fn norm(v: const Entry[:]) -> scalar {
    sqrt(v.fold(0 as scalar) { acc, e => acc + e.val * e.val })
}

fn isub(u: Entry[>..<]&, v: const Entry[:]) {
    var w: Entry[>..] = [];
    var i = 0;
    var j = 0;
    while i < u.len || j < v.len {
        if j == v.len || i < u.len && u[i].id < v[j].id {
            w.push(Entry { u[i].id, u[i].val });
            i++;
        } else if i == u.len || u[i].id > v[j].id {
            w.push(Entry { v[j].id, -v[j].val });
            j++;
        } else {
            let val = u[i].val - v[j].val;
            if val != 0 {
                w.push(Entry { u[i].id, val });
            }
            i++;
            j++;
        }
    }
    u = w.copy(); // Not truly in-place, but could it be actually better?
}

fn dot(u: const Entry[:], v: const Entry[:]) -> scalar {
    var val: scalar = 0;
    var i = 0;
    var j = 0;
    while i < u.len && j < v.len {
        if u[i].id == v[j].id {
            val += u[i].val * v[j].val;
        }
        if u[i].id <= v[j].id {
            i++;
        } else if u[i].id >= v[j].id {
            j++;
        }
    }
    val
}

fn parse_coordinates(s: const u8[:]) -> v2 {
    let x, y, ok = split_once(s, ',');
    assert(ok);
    v2 { x.parse_int(), y.parse_int() }
}

fn common(input: const u8[:], target: const u8[:]) -> u8[>..] {
    var n2v = dictionary<const u8[:], vid> {}; // name to vid
    var index: vid = -1;
    var vt:    vid = -1; // target vid

    fn get_vid(name: const u8[:]) -> vid {
        let v = n2v.get(name);
        if v == null {
            index++;
            n2v.insert(name, index);
            if name == target {
                vt = index;
            }
            index
        } else {
            v
        }
    }

    var q:     Entry[>..]  = [];
    var qids:  vid[>..]    = [0];
    var ru:    Entry[>..]  = []; // upper elements
    var ruids: vid[>..]    = [0];
    var rd:    scalar[>..] = []; // diagonal elements
    var b:     v2[>..]     = [];
    var i:     vid         = 0;
    input.trim().each_split('\n') {
        let line = it.trim().split(' ');
        var ai: Entry[..3] = [];
        var bi = v2 { 0, 0 };
        let u = get_vid(line[0]);
        match line[2][0] {
            'a' => {
                bi = parse_coordinates(line[3]);
                ai = [Entry { u, 1 }];
            },
            '+', '-' => {
                bi = parse_coordinates(line[2]);
                let v = get_vid(line[4]);
                ai = [Entry { u, 1 }, Entry { v, -1 }];
            },
            'b' => {
                let v = get_vid(line[3]);
                let w = get_vid(line[5]);
                ai = [Entry { u, 2 }, Entry { v, -1 }, Entry { w, -1 }];
            },
            _ => {
                abort(str("Unexpected input: ", it))
            },
        }
        ai.sort() { a, b => a.id < b.id };

        // A^T = QR
        var qi:  Entry[>..<] = ai.copy();
        var rui: Entry[>..]  = [];
        for j in i as vid {
            let qj = q[qids[j]..qids[j + 1]];
            let rij = ai.dot(qj);
            guard rij != 0;
            rui.push(Entry { j, rij });
            qi.isub(qj.scale(rij));
        }
        let rii = qi.norm();
        if rii == 0 { // rii == 0 means ai is spanned by the previous a's. Remove that row
            // That actually doesn't happen with my input
            if i < vt {
                vt--;
            }
        } else {
            b.push(bi);
            qi.iscale(1 / rii);
            q.append(qi);
            qids.push(qids[qids.len - 1] + qi.len as vid);
            ru.append(rui);
            ruids.push(ruids[ruids.len - 1] + rui.len as vid);
            rd.push(rii);
            i++;
        }
    }

    // R^Ty = b
    var y: v2[>..] = [];
    for bi, i in b {
        var yi = bi;
        for rij in ru[ruids[i]..ruids[i + 1]] {
            yi -= rij.val * y[rij.id];
        }
        yi /= rd[i];
        y.push(yi);
    }

    // x = Qy, just needs the target row
    var x = v2 { 0, 0 };
    for yi, i in y {
        x += q[qids[i]..qids[i + 1]].at(vt) * yi;
    }

    str(x.x.round() as coord, ",", x.y.round() as coord)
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
