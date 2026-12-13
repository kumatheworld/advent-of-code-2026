// The command line of this repository:
//
//   goose aoc.goose -- scaffold <day> [--no-download]
//   goose aoc.goose -- download <day>
//   goose aoc.goose -- day <day>
//   goose aoc.goose -- all
//   goose aoc.goose -- test [<day>]
//   goose aoc.goose -- submit <day> <part> [<answer>]
//
// `scaffold` and `download` run here. This program does not import the
// solutions, so they work even while one of them does not compile. The other
// commands run src/solve.goose, which does import them, as a child process.
// Before that, the day registry is brought up to date with src/, so adding,
// renaming or deleting a day module by hand needs no extra step.
//
// Add --release to day, all, test or submit to build src/solve.goose natively
// with optimizations (goose build) instead of running it in-process; it is
// rebuilt only when a source has changed.

import std;
import os;
import src.aoc.template;
import src.aoc.registry;
import src.aoc.scaffold;

extern "c" {
    fn chdir(path: const u8&) -> i32;
}

// Rebuilds build/solve only when a Goose source or sidecar is newer than it.
let RELEASE_BUILD = """
    if [ ! -x build/solve ] || [ -n "$(find . \( -name '*.goose' -o -name '*.build' \) -newer build/solve | head -n 1)" ]; then
        goose build -O2 src/solve.goose -o build/solve >/dev/null || exit 1
    fi
    """;

// Everything in the repository is found relative to its root, wherever this
// is run from.
fn enter_repository() {
    let root = str(resource_dir(), "\0");
    guard chdir(root[0]) == 0 else { aoc::fail("cannot change to the repository directory"); }
}

fn main() {
    var release = false;
    var rest: const u8[:][>..] = [];
    for a, i in args() {
        if i == 0 { continue; }
        if a == "--release" { release = true; } else { rest.push(a); }
    }
    guard rest.len > 0 else { aoc::usage(); }
    enter_repository();

    if rest[0] == "scaffold" || rest[0] == "download" {
        guard rest.len >= 2 else { aoc::usage(); }
        let day = aoc::parse_day(rest[1]);
        if rest[0] == "download" {
            guard rest.len == 2 else { aoc::usage(); }
            if !aoc::download_input(day) { exit(1); }
            return;
        }
        var download = true;
        for x in rest[2..] {
            if x == "--no-download" { download = false; } else { aoc::fail(str("unknown option ", x)); }
        }
        scaffold::new_day(day, download);
        return;
    }

    // Anything else is for solve.goose, which prints the usage for a command
    // it does not know.
    registry::sync(false);
    var command: u8[>..] = [];
    if release {
        command.append(RELEASE_BUILD);
        command.append("\nbuild/solve");
    } else {
        command.append("goose src/solve.goose --");
    }
    for a in rest {
        command.push(' ');
        aoc::shell_quote(command, a);
    }
    exit(aoc::run(command));
}
