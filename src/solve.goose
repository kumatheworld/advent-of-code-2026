// Runs and tests solutions. aoc.goose starts it from the repository root
// (`goose aoc.goose -- day 1`); it is a program of its own because it imports
// every day, so a day that does not compile stops only this program.
//
//   goose src/solve.goose -- day <day>               run one day
//   goose src/solve.goose -- all                     run every day
//   goose src/solve.goose -- test [<day>]            test one day, or every day
//   goose src/solve.goose -- answer <day> <part>     print just one answer
//
// `answer` is what `submit` uses to get an answer to send. This program never
// talks to the website or starts another program, so it calls nothing from the
// C library and needs no sidecar to name it (see aoc.build).

import std;
import os;
import aoc.template;
import days;

fn require_day(day: i64) {
    guard contains(days::ALL, day) else {
        aoc::fail(str("day ", day, " has no solution yet: run `goose aoc.goose -- scaffold ", day, "`"));
    }
}

fn require_input(day: i64, input: u8[>..]&) {
    guard aoc::read_input(day, input) else {
        aoc::fail(str("no input at ", aoc::input_path(day), ": run `goose aoc.goose -- download ", day, "`"));
    }
}

// Runs `part` of `day`, timing it, and appends the answer to `out`.
fn solve_timed(day: i64, part: i64, input: const u8[:], out: u8[>..]&) -> i64 {
    let t0 = clock_ns();
    days::solve(day, part, input, out);
    return clock_ns() - t0;
}

fn run_day(day: i64) {
    var input: u8[>..] = [];
    require_input(day, input);
    for part in 1..3 {
        var result: u8[>..] = [];
        let ns = solve_timed(day, part, input, result);
        aoc::print_part(part, result, ns);
    }
}

fn run_all() {
    guard days::ALL.len > 0 else {
        print("No days yet: run `goose aoc.goose -- scaffold 1`");
        return;
    }
    for day in days::ALL {
        print("----------");
        print("| Day ", aoc::pad2(day), " |");
        print("----------");
        if file_exists(aoc::input_path(day)) {
            run_day(day);
        } else {
            print("(no input at ", aoc::input_path(day), ")");
        }
        print("");
    }
}

// Tests `day`, or every day when it is 0. Exits 1 if any check failed.
fn run_tests(day: i64) {
    var t = aoc::Tests { passed: 0, failed: 0 };
    for d in days::ALL {
        if day == 0 || d == day {
            print("Day ", aoc::pad2(d));
            days::test(d, t);
        }
    }
    print(t.passed, " passed, ", t.failed, " failed");
    if t.failed > 0 { exit(1); }
}

// Prints the answer to `part` of `day` and nothing else on stdout. The
// timing goes to stderr, so it still shows when stdout is captured.
fn run_answer(day: i64, part: i64) {
    require_day(day);
    var input: u8[>..] = [];
    require_input(day, input);
    var result: u8[>..] = [];
    let ns = solve_timed(day, part, input, result);
    write_stderr(str(aoc::part_line(part, result, ns), "\n"));
    guard result.len > 0 else { aoc::fail(str("day ", day, " part ", part, " is unsolved: nothing to submit")); }
    print(result);
}

fn main() {
    let a = args();
    guard a.len >= 2 else { aoc::usage(); }
    let command = a[1];
    if command == "day" && a.len == 3 {
        let day = aoc::parse_day(a[2]);
        require_day(day);
        run_day(day);
    } else if command == "all" && a.len == 2 {
        run_all();
    } else if command == "test" && a.len <= 3 {
        var day = 0;
        if a.len == 3 {
            day = aoc::parse_day(a[2]);
            require_day(day);
        }
        run_tests(day);
    } else if command == "answer" && a.len == 4 {
        run_answer(aoc::parse_day(a[2]), aoc::parse_part(a[3]));
    } else {
        aoc::usage();
    }
}
