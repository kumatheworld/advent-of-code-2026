// Generates src/days.goose, the registry through which solve.goose reaches
// every day's module in src/. The registry is plain Goose, since a program
// is compiled whole and has no other way to find the days.

import std;
import os;
import .template;
namespace registry;

let DAYS_FILE = "src/days.goose";

// The days that have a module in `root`/src/, in order.
fn existing_days(root: const u8[:]) -> i64[>..] {
    var days:    i64[>..] = [];
    var listing: u8[>..]  = [];
    if !list_dir(str(root, "src"), listing) { return days; }
    each_split(listing, '\n') {
        if starts_with(it, "day") && ends_with(it, ".goose") && it.len == 11 {
            let d, ok = parse_int(it[3..5]);
            if ok && d >= 1 && d <= 25 { days.push(d); }
        }
    };
    sort(days);
    return days;
}

// The source of src/days.goose, which dispatches to every day in `days`.
fn registry_source(days: i64[:]) -> u8[>..] {
    var s: u8[>..] = [];
    s.append("""
        // Generated from the modules in src/ by src/aoc/registry.goose: do not edit.
        // goose aoc.goose rewrites it whenever a day is added or removed.

        import .aoc.template;

        """);
    for d in days { format(s, "import .day", aoc::pad2(d), ";\n"); }
    s.append("""

        namespace days;

        // The days with a solution, in order.
        let ALL: i64[] = [
        """);
    for d, i in days {
        if i > 0 { s.append(", "); }
        format(s, d);
    }
    s.append("""
        ];

        // Runs `part` of `day` on `input`. False if there is no such day.
        fn solve(day: i64, part: i64, input: const u8[:], out: u8[>..]&) -> bool {
            match day {

        """);
    for d in days {
        let dd = aoc::pad2(d);
        format(s, "        ", d, " => {\n");
        format(s, "            if part == 1 { out.append(day", dd, "::part1(input)); } else { out.append(day", dd, "::part2(input)); }\n");
        s.append("        },\n");
    }
    s.append("""
                _ => { return false; },
            }
            return true;
        }

        // Runs the tests of `day`. False if there is no such day.
        fn test(day: i64, t: aoc::Tests&) -> bool {
            match day {

        """);
    for d in days { format(s, "        ", d, " => { day", aoc::pad2(d), "::tests(t); },\n"); }
    s.append("""
                _ => { return false; },
            }
            return true;
        }

        """);
    return s;
}

// Rewrites src/days.goose from the modules in src/ if it is out of date.
// `root` is the repository directory, with a trailing separator, or "" for
// the current directory. Prints what it did; with `verbose` false, only when
// it changed the file.
fn sync(verbose: bool, root: const u8[:] = "") {
    let source = registry_source(existing_days(root));
    let path = str(root, DAYS_FILE);
    var old: u8[>..] = [];
    read_file(path, old);
    if old == source {
        if verbose { print("Day registry already up to date"); }
        return;
    }
    guard write_file(path, source) else { aoc::fail(str("cannot write ", path)); }
    print("Updated day registry ", DAYS_FILE);
}
