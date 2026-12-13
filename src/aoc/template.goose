// Shared helpers for the Advent of Code template: the year, puzzle inputs and
// examples, answers, a tiny test harness, and the adventofcode.com client.
//
// Goose has no HTTP client, so requests go through `curl`, started with the C
// library's `popen`. The session cookie is written to curl's standard input
// as a config file (`curl -K -`), so it never appears in a process listing
// or in a file other than session.cookie.

import std;
import os;
namespace aoc;

// ---------------------------------------------------------------- the C library

extern "c" {
    fn popen(command: const u8&, mode: const u8&) -> u64;
    fn pclose(stream: u64) -> i32;
    fn fwrite(data: const u8&, size: u64, count: u64, stream: u64) -> u64;
    fn system(command: const u8&) -> i32;
}

// Appends `s` as one single-quoted /bin/sh word, whatever it contains.
fn shell_quote(out: u8[>..]&, s: const u8[:]) {
    out.push('\'');
    for c in s {
        if c == '\'' { out.append("'\\''"); } else { out.push(c); }
    }
    out.push('\'');
}

// Runs `command` through /bin/sh, with this process's standard streams, and
// returns its exit status (128 + the signal number if a signal ended it).
fn run(command: const u8[:]) -> i32 {
    let cmd = str(command, "\0");
    let status = system(cmd[0]);
    guard status != -1 else { return 127; }
    let signal = status & 0x7f;
    if signal != 0 { return 128 + signal; }
    return (status >> 8) & 0xff;
}

// Runs `command` through /bin/sh with `stdin_text` on its standard input.
// True when the command exits with status 0.
fn run_with_stdin(command: const u8[:], stdin_text: const u8[:]) -> bool {
    let cmd = str(command, "\0");
    let stream = popen(cmd[0], "w\0"[0]);
    guard stream != 0 else { return false; }
    if stdin_text.len > 0 {
        fwrite(stdin_text[0], 1, stdin_text.len as u64, stream);
    }
    return pclose(stream) == 0;
}

// ---------------------------------------------------------------- configuration

let YEAR_FILE = ".aoc-year";
let COOKIE_FILE = "session.cookie";
let USER_AGENT = "github.com/kumatheworld/advent-of-code-goose";

// The commands of aoc.goose, which scaffold.goose and solve.goose also print
// when they are run with arguments they do not take.
let USAGE = """
    usage: goose aoc.goose -- <command> [args...]

      scaffold <day> [--no-download]   create src/dayDD.goose, download input
      download <day>                   download data/inputs/DD.txt
      day <day>                        run one day
      all                              run every day
      test [<day>]                     test one day, or every day
      submit <day> <part> [<answer>]   submit (computes the answer if omitted)

    Add --release to day, all, test or submit to build natively with
    optimizations instead of running in-process.
    """;

// Prints the usage to stderr and exits with status 2.
fn usage() {
    write_stderr(str(USAGE, "\n"));
    exit(2);
}

// The puzzle year: $AOC_YEAR if set, otherwise the number in .aoc-year.
fn year() -> i64 {
    var text: u8[>..] = [];
    if !env("AOC_YEAR", text) || trim(text).len == 0 {
        text.clear();
        guard read_file(YEAR_FILE, text) else {
            abort(str("cannot read ", YEAR_FILE, ": run from the repository root"));
        }
    }
    let y, ok = parse_int(trim(text));
    guard ok && y >= 2015 else { abort(str("not a valid year: '", trim(text), "'")); }
    return y;
}

// "01" for 1: the form days take in file and module names.
fn pad2(day: i64) -> u8[>..] {
    var s: u8[>..] = [];
    format_int(s, day, 10, 2, '0');
    return s;
}

// Parses a day number from the command line; exits with a message if invalid.
fn parse_day(s: const u8[:]) -> i64 {
    let d, ok = parse_int(trim(s));
    guard ok && d >= 1 && d <= 25 else { fail(str("not a day between 1 and 25: '", s, "'")); }
    return d;
}

// Parses a part number (1 or 2); exits with a message if invalid.
fn parse_part(s: const u8[:]) -> i64 {
    let p, ok = parse_int(trim(s));
    guard ok && (p == 1 || p == 2) else { fail(str("not a part (1 or 2): '", s, "'")); }
    return p;
}

// Prints `message` to stderr and exits with status 1.
fn fail(message: const u8[:]) {
    write_stderr(str("error: ", message, "\n"));
    exit(1);
}

// Creates `path` and any missing folders above it. False if it fails.
fn make_dirs(path: const u8[:]) -> bool {
    for i in 1..path.len {
        if path[i] == '/' { make_dir(path[..i]); }
    }
    return make_dir(path);
}

// ---------------------------------------------------------------- inputs

fn input_path(day: i64) -> u8[>..] { return str("data/inputs/", pad2(day), ".txt"); }

fn example_path(day: i64, n: i64) -> u8[>..] {
    return str("data/examples/", pad2(day), "-", n, ".txt");
}

// The puzzle input for `day`, or false if it has not been downloaded.
fn read_input(day: i64, out: u8[>..]&) -> bool { return read_file(input_path(day), out); }

// Example `n` of `day` (data/examples/DD-N.txt). Empty, with a warning, if
// the file is missing.
fn read_example(day: i64, n: i64) -> u8[>..] {
    var text: u8[>..] = [];
    if !read_file(example_path(day, n), text) {
        write_stderr(str("warning: missing example file ", example_path(day, n), "\n"));
    }
    return text;
}

// ---------------------------------------------------------------- answers

// An answer is text, so numeric and string answers look the same. An empty
// answer means "not solved yet", like Nothing in the Haskell template.
fn answer(x: i64) -> u8[>..] { return str(x); }
fn answer(x: u64) -> u8[>..] { return str(x); }
fn answer(s: const u8[:]) -> u8[>..] {
    var out: u8[>..] = [];
    out.append(s);
    return out;
}
fn unsolved() -> u8[>..] { return []; }

fn format_duration(out: u8[>..]&, ns: i64) {
    if ns < 1000 {
        format(out, ns, "ns");
    } else if ns < 1000000 {
        format_flt(out, ns / 1000.0, 1);
        out.append("µs");
    } else if ns < 1000000000 {
        format_flt(out, ns / 1000000.0, 1);
        out.append("ms");
    } else {
        format_flt(out, ns / 1000000000.0, 2);
        out.append("s");
    }
}

// One part's result as a line, e.g. "Part 1: 42 (1.3ms)".
fn part_line(part: i64, result: const u8[:], ns: i64) -> u8[>..] {
    var line: u8[>..] = [];
    format(line, "Part ", part, ": ");
    if result.len == 0 {
        line.append("(unsolved)");
    } else {
        format(line, result, " (");
        format_duration(line, ns);
        line.append(")");
    }
    return line;
}

fn print_part(part: i64, result: const u8[:], ns: i64) { print(part_line(part, result, ns)); }

// ---------------------------------------------------------------- tests

struct Tests { passed: i64, failed: i64 }

// Records one check of `got` against `want`, printing a line for it.
fn check(t: Tests&, name: const u8[:], got: const u8[:], want: const u8[:]) {
    if got == want {
        t.passed++;
        print("  ok    ", name);
    } else {
        t.failed++;
        print("  FAIL  ", name, ": expected '", want, "', got '", got, "'");
    }
}

// ---------------------------------------------------------------- the website

// Appends the session cookie from session.cookie, without surrounding
// whitespace. If there is none, says so on stderr and returns false.
fn session(out: u8[>..]&) -> bool {
    var text: u8[>..] = [];
    read_file(COOKIE_FILE, text);
    let value = trim(text);
    guard value.len > 0 else {
        write_stderr(str("error: no session cookie: put it in ", COOKIE_FILE, "\n"));
        return false;
    }
    out.append(value);
    return true;
}

// Appends `value` as a double-quoted curl config string.
fn quote_config(out: u8[>..]&, value: const u8[:]) {
    out.push('"');
    for c in value {
        if c == '"' || c == '\\' { out.push('\\'); }
        out.push(c);
    }
    out.push('"');
}

// A curl config with the URL, user agent and session cookie set.
fn curl_config(url: const u8[:], cookie: const u8[:]) -> u8[>..] {
    var cfg: u8[>..] = [];
    cfg.append("url = ");
    quote_config(cfg, url);
    cfg.append("\nuser-agent = ");
    quote_config(cfg, USER_AGENT);
    cfg.append("\ncookie = ");
    quote_config(cfg, str("session=", cookie));
    cfg.append("\n");
    return cfg;
}

// Runs curl with `cfg` as its config, writing the response body to
// `out_path`. --fail makes HTTP errors (such as a bad cookie) fail the call.
fn curl(cfg: const u8[:], out_path: const u8[:]) -> bool {
    var command: u8[>..] = [];
    command.append("curl --silent --show-error --fail --config - --output ");
    shell_quote(command, out_path);
    return run_with_stdin(command, cfg);
}

// Downloads the input for `day` to data/inputs/DD.txt. Keeps an existing
// file. True when the input is there afterwards.
fn download_input(day: i64) -> bool {
    let path = input_path(day);
    if file_exists(path) {
        print("Input for day ", day, " already exists at ", path);
        return true;
    }
    var cookie: u8[>..] = [];
    guard session(cookie) else { return false; }
    make_dirs("data/inputs");
    let url = str("https://adventofcode.com/", year(), "/day/", day, "/input");
    let part_path = str(path, ".part");
    guard curl(curl_config(url, cookie), part_path) else {
        delete_file(part_path);
        write_stderr(str("error: could not download ", url, " (is the puzzle out, and is the cookie valid?)\n"));
        return false;
    }
    rename_file(part_path, path);
    print("Downloaded input for day ", day, " to ", path);
    return true;
}

let ENTITIES = [["&amp;", "&"], ["&lt;", "<"], ["&gt;", ">"], ["&quot;", "\""], ["&#39;", "'"], ["&apos;", "'"]];

// Appends the text of `html` with its tags removed and common entities decoded.
fn strip_html(out: u8[>..]&, html: const u8[:]) {
    var i = 0;
    while i < html.len {
        let c = html[i];
        if c == '<' {
            let close = find(html[i..], ">");
            guard close >= 0 else { break; }
            i += close + 1;
            continue;
        }
        var entity = 0;
        if c == '&' {
            for e in ENTITIES {
                if starts_with(html[i..], e[0]) {
                    out.append(e[1]);
                    entity = e[0].len;
                    break;
                }
            }
        }
        if entity > 0 {
            i += entity;
        } else {
            out.push(c);
            i++;
        }
    }
}

// ---------------------------------------------------------------- submissions

// Every answer the site has judged, one per line:
// "<year> <day> <part> <verdict> <answer>", the verdict being right, wrong,
// low or high. It keeps `submit` from sending an answer that cannot be right,
// since each wrong answer locks you out for a minute or more.
let SUBMISSIONS_FILE = "data/submissions.txt";

// The fields of one line of SUBMISSIONS_FILE, and whether it parsed.
fn parse_submission(line: const u8[:]) -> i64, i64, i64, const u8[:], const u8[:], bool {
    let y_text, rest1, ok1 = split_once(line, ' ');
    let d_text, rest2, ok2 = split_once(rest1, ' ');
    let p_text, rest3, ok3 = split_once(rest2, ' ');
    let verdict, answer, ok4 = split_once(rest3, ' ');
    let y, ok5 = parse_int(y_text);
    let d, ok6 = parse_int(d_text);
    let p, ok7 = parse_int(p_text);
    return y, d, p, verdict, answer, ok1 && ok2 && ok3 && ok4 && ok5 && ok6 && ok7;
}

// Why `answer` for `day` and `part` should not be submitted, judging by
// earlier submissions, or "" if nothing rules it out.
fn known_bad(y: i64, day: i64, part: i64, answer: const u8[:]) -> u8[>..] {
    var reason: u8[>..] = [];
    var text:   u8[>..] = [];
    if !read_file(SUBMISSIONS_FILE, text) { return reason; }
    let n, numeric = parse_int(answer);
    each_split(text, '\n') {
        let ry, rd, rp, verdict, recorded, ok = parse_submission(trim_end(it));
        if reason.len == 0 && ok && ry == y && rd == day && rp == part {
            let m, recorded_numeric = parse_int(recorded);
            if verdict == "right" {
                format(reason, "this part is already solved, with '", recorded, "'");
            } else if recorded == answer {
                format(reason, "'", answer, "' was already submitted, and was ");
                if verdict != "wrong" { reason.append("too "); }
                reason.append(verdict);
            } else if numeric && recorded_numeric && verdict == "low" && n <= m {
                format(reason, answer, " is not more than ", m, ", which was too low");
            } else if numeric && recorded_numeric && verdict == "high" && n >= m {
                format(reason, answer, " is not less than ", m, ", which was too high");
            }
        }
    };
    return reason;
}

// The verdict in the site's reply to an answer, or "" if it judged none
// (a lockout, or a part that is not open).
fn verdict_of(html: const u8[:]) -> const u8[:] {
    if find(html, "That's the right answer") >= 0 { return "right"; }
    guard find(html, "That's not the right answer") >= 0 else { return ""; }
    if find(html, "too low") >= 0 { return "low"; }
    if find(html, "too high") >= 0 { return "high"; }
    return "wrong";
}

// Submits `answer` for `day` and `part`, prints the site's reply, and
// returns true if the answer was accepted. Refuses, without contacting the
// site, an answer that earlier submissions show cannot be right.
fn submit(day: i64, part: i64, answer: const u8[:]) -> bool {
    let y = year();
    let reason = known_bad(y, day, part, answer);
    guard reason.len == 0 else {
        write_stderr(str("error: not submitting: ", reason, "\n"));
        write_stderr(str("(delete its line from ", SUBMISSIONS_FILE, " to submit anyway)\n"));
        return false;
    }
    var cookie: u8[>..] = [];
    guard session(cookie) else { return false; }
    let url = str("https://adventofcode.com/", y, "/day/", day, "/answer");
    var cfg = curl_config(url, cookie);
    format(cfg, "data = \"level=", part, "\"\ndata-urlencode = ");
    quote_config(cfg, str("answer=", answer));
    cfg.append("\n");

    let out_path = str("data/.submit-", pad2(day), "-", part, ".html");
    make_dirs("data");
    print("Submitting '", answer, "' for day ", day, " part ", part, "...");
    let ok = curl(cfg, out_path);
    var html: u8[>..] = [];
    read_file(out_path, html);
    delete_file(out_path);
    guard ok else {
        write_stderr(str("error: could not submit to ", url, "\n"));
        return false;
    }

    // The verdict is the page's <article>.
    let start = find(html, "<article>");
    let end = find(html, "</article>");
    var text: u8[>..] = [];
    if start >= 0 && end > start {
        strip_html(text, html[start..end]);
    } else {
        strip_html(text, html);
    }
    print(trim(text));

    let verdict = verdict_of(html);
    if verdict.len > 0 {
        append_file(SUBMISSIONS_FILE, str(y, " ", day, " ", part, " ", verdict, " ", answer, "\n"));
    }
    return verdict == "right";
}
