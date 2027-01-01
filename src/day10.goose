import dictionary;
import .aoc.template;
import .matrix;
namespace day10;

struct IJD { ij: IJ, d: direction }

fn common<F>(input: const u8[:]) -> u8[>..] {
    var product: i64 = 1;
    input.trim().each_split("\n\n") {
        let mat = read_matrix<u8>(it) { it };
        let width = {
            let w = mat.a[mat.n + 2..].find_index() { it == '@' } as matsize;
            if w == -1 { mat.n - 2 } else { w }
        };
        let num_robots = mat.n / (width + 1);
        let robots: IJ[>..] = [];
        for k in num_robots {
            let robot = IJ { 1, 1 + k * (width + 1) };
            robots.push(robot);
        }
        let steps = F(mat, robots, width);
        product *= steps;
    }
    str(product)
}

fn bfs1(mat: const Matrix<u8>&, robot: IJ) -> i64 {
    var ijds: IJD[>..] = [];
    for d: direction in 2..4 {
        let ij_next = robot + d4[d];
        guard mat.get(ij_next) != '#';
        ijds.push(IJD { robot, d });
    }
    var step = 0;
    loop {
        step += 1;
        let ijds_next: IJD[>..] = [];
        for ijd in ijds {
            for d: direction in 4 {
                guard d != ijd.d.opposite();
                let ij_next = ijd.ij + d4[d];
                let c = mat.get(ij_next);
                match c {
                    'S' => { return step; },
                    '.' => { ijds_next.push(IJD { ij_next, d }); },
                    '#', '@' => {},
                    _ => { abort(str("Unexpected character: ", c)); },
                }
            }
        }
        ijds = ijds_next.copy();
    }
    -1
}

fn bfs2(mat: const Matrix<u8>&, robots0: IJ[:], width: matsize) -> i64 {
    let bits = ilog2(width * (mat.m - 2)) + 1;
    fn serialize(ijs: IJ[:]) -> i64 { // Big endian
        ijs.fold(0) { acc, ij => (acc << bits) | ((width * (ij.i - 1) + (ij.j % (width + 1) - 1))) }
    }
    fn deserialize(serial: i64) -> IJ[] {
        let ijs: IJ[>..] = [];
        for k in robots0.len {
            let s = (((1 << bits) - 1) & (serial >> ((robots0.len - k - 1) * bits))) as matsize;
            let ij = IJ { s / width + 1, k as matsize * (width + 1) + s % width + 1 };
            ijs.push(ij);
        }
        ijs
    }
    let d4rev = [d4[3], d4[2], d4[1], d4[0]]; // Speeds up the last round of search
    let serial0 = robots0.serialize();
    var serials: i64[>..] = [serial0];
    var v1 = dictionary<i64, bool> {}; // visited 0~1 step before
    var v2 = dictionary<i64, bool> {}; // visited 2 steps before
    v1.insert(serial0, true);
    var step = 0;
    loop {
        step += 1;
        let serials_next: i64[>..] = [];
        for serial in serials {
            let robots = serial.deserialize();
            for d in d4rev {
                let robots_new: IJ[>..] = [];
                for robot in robots {
                    let ijd = robot + d;
                    robots_new.push(if mat.get(ijd) == '#' { robot } else { ijd });
                }
                for robot, k in robots_new {
                    if mat.get(robot) != 'S' { break; }
                    if k == robots0.len - 1 { return step; }
                }
                let serial_new = robots_new.serialize();
                guard v1.get(serial_new) == null && v2.get(serial_new) == null;
                v1.insert(serial_new, true);
                serials_next.push(serial_new);
            }
        }
        v2 = v1.copy();
        v1.clear();
        serials = serials_next.copy();
    }
    -1
}

fn part1(input: const u8[:]) -> u8[>..] {
    common(input) { mat, robots, _ => robots.fold(0) { acc, robot => acc + mat.bfs1(robot) } }
}

fn part2(input: const u8[:]) -> u8[>..] {
    common(input) { mat, robots, width => mat.bfs2(robots, width) }
}

// Checks against the examples in data/examples/10-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(10, 1);
    t.check("part 1, example 1", part1(example1), "48384");
    t.check("part 2, example 1", part2(example1), str(21 * 16 * 34));
}
