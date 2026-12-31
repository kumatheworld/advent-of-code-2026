import .aoc.template;
import .matrix;
namespace day10;

struct IJD { ij: IJ, d: direction }

recursive fn bfs(mat: const Matrix<u8>&, robot: IJ) -> i64 {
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

fn part1(input: const u8[:]) -> u8[>..] {
    var product: i64 = 1;
    input.trim().each_split("\n\n") {
        let mat = read_matrix<u8>(it) { it };
        let width: matsize = mat.a[mat.n + 2..].find_index() { it == '@' } as matsize;
        let num_robots = mat.n / (width + 1);
        var steps = 0;
        for k in num_robots {
            let robot = IJ { 1, 1 + k * (width + 1) };
            let step = mat.bfs(robot);
            steps += step;
        }
        product *= steps;
    }
    str(product)
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/10-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(10, 1);
    t.check("part 1, example 1", part1(example1), "48384");
    t.check("part 2, example 1", part2(example1), str(21 * 16 * 34));
}
