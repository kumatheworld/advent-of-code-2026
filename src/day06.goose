import dictionary;
import .aoc.template;
namespace day06;

const deg_max = 4;
const none = -1;
type vertex = i16;
type vertices = vertex[..deg_max];
struct AdjList {
    u:  vertex,
    vs: vertices,
}

fn part1(input: const u8[:]) -> u8[>..] {
    var g = dictionary<vertex, vertices> {};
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
                ws.remove_at(ws.find_index() { it == al.u }) // No direct removal?
            }
        }
    }
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/06-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(6, 1);
    t.check("part 1, example 1", part1(example), "6");
    t.check("part 2, example 1", part2(example), "12,22");
}
