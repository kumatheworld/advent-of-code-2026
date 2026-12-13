// The command line of this repository:
//
//   goose aoc.goose -- scaffold <day> [--no-download]
//   goose aoc.goose -- download <day>
//   goose aoc.goose -- day <day>
//   goose aoc.goose -- all
//   goose aoc.goose -- test [<day>]
//   goose aoc.goose -- submit <day> <part> [<answer>]
//
// `scaffold`, `download` and `submit` run here. This program does not import
// the solutions, so they work even while one of them does not compile. The
// other commands run src/solve.goose, which does import them, as a child
// process, and so does `submit` when it has to compute the answer. Before
// that, the day registry is brought up to date with src/, so adding, renaming
// or deleting a day module by hand needs no extra step.
//
// This is the only program that uses the C library (to start curl and
// src/solve.goose), which is why only aoc.build names it.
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

// The shell command that runs src/solve.goose, in-process or, with `release`,
// natively, with `solve_args`.
fn solve_command(release: bool, solve_args: const u8[:][:]) -> u8[>..] {
    var command: u8[>..] = [];
    if release {
        command.append(RELEASE_BUILD);
        command.append("\nbuild/solve");
    } else {
        command.append("goose src/solve.goose --");
    }
    for a in solve_args {
        command.push(' ');
        aoc::shell_quote(command, a);
    }
    return command;
}

// Submits an answer for a part, which is the one given or, without one, what
// src/solve.goose computes. Exits with status 1 unless it was accepted.
fn submit(day: i64, part: i64, given: const u8[:], release: bool) {
    var answer: u8[>..] = [];
    if given.len > 0 {
        answer.append(given);
    } else {
        registry::sync(false);
        let path = "data/.submit-answer.txt";
        aoc::make_dirs("data");
        let day_text = str(day);
        let part_text = str(part);
        var solve_args: const u8[:][>..] = [];
        solve_args.push("answer");
        solve_args.push(day_text);
        solve_args.push(part_text);
        var command = solve_command(release, solve_args);
        command.append(" > ");
        aoc::shell_quote(command, path);
        let status = aoc::run(command);
        read_file(path, answer);
        delete_file(path);
        if status != 0 { exit(status); }
    }
    if !aoc::submit(day, part, trim(answer)) { exit(1); }
}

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

    if rest[0] == "submit" {
        guard rest.len == 3 || rest.len == 4 else { aoc::usage(); }
        submit(aoc::parse_day(rest[1]), aoc::parse_part(rest[2]), if rest.len == 4 { rest[3] } else { "" }, release);
        return;
    }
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
    exit(aoc::run(solve_command(release, rest)));
}
