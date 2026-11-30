// Shortcuts for the Goose programs in this repository.
//
//   goose aoc.goose -- scaffold <day> [--no-download]
//   goose aoc.goose -- download <day>
//   goose aoc.goose -- day <day>
//   goose aoc.goose -- all
//   goose aoc.goose -- test [<day>]
//   goose aoc.goose -- submit <day> <part> [<answer>]
//
// It runs scaffold.goose or solve.goose as a child process, so scaffolding
// still works while a solution does not compile. Before running solutions it
// brings src/days.goose up to date with src/, so adding, renaming or deleting
// a day module by hand needs no extra step. Add --release to day, all,
// test or submit to build solve.goose natively with optimizations
// (goose build) instead of running it in-process; it is rebuilt only when
// a source has changed.

import std;
import os;
import src.aoc.template;
import src.aoc.registry;

// Rebuilds build/solve only when a Goose source or sidecar is newer than it.
let RELEASE_BUILD = """
    if [ ! -x build/solve ] || [ -n "$(find . \( -name '*.goose' -o -name '*.build' \) -newer build/solve | head -n 1)" ]; then
        goose build -O2 solve.goose -o build/solve >/dev/null || exit 1
    fi
    """;

fn main() {
    var release = false;
    var rest: const u8[:][>..] = [];
    for a, i in args() {
        if i == 0 { continue; }
        if a == "--release" { release = true; } else { rest.push(a); }
    }
    guard rest.len > 0 else { aoc::usage(); }

    // Run from this file's directory, as scaffold.goose and solve.goose expect.
    let root = resource_dir();
    var command: u8[>..] = [];
    command.append("cd ");
    aoc::shell_quote(command, root);
    command.append(" || exit 1\n");

    // scaffold.goose takes scaffold and download; solve.goose takes the rest,
    // and prints the usage for a command that neither knows.
    if rest[0] == "scaffold" || rest[0] == "download" {
        command.append("goose scaffold.goose --");
    } else {
        registry::sync(false, root);
        if release {
            command.append(RELEASE_BUILD);
            command.append("\nbuild/solve");
        } else {
            command.append("goose solve.goose --");
        }
    }
    for a in rest {
        command.push(' ');
        aoc::shell_quote(command, a);
    }
    exit(aoc::run(command));
}
