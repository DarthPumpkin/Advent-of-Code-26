// Advent of Code 2026, Day 4
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day04.goose -- one input.txt
//  goose run day04.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 04 both
//
import os;
import std;

namespace day04;

// Tunable parameter for perforamnce optimization
let PREFILTER_WINDOW = 64;

type Solution = u32;
struct Position { i: i32, j: i32 }

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    var total: Solution = 0;
    match input.part {
        One => {
            each_split(text, '\n') { line =>
                let line_sol = solve_line(line);
                total += line_sol;
            };
        },
        Two => {
            let line: u8[>..] = [];
            for c in text {
                if c == '\n' {
                    // skip
                } else {
                    line.push(c);
                }
            }
            total = solve_line(line);
        },
    }
    return total, Error.Ok
}

inline fn solve_line(line: u8[:]) -> Solution {
    for pattern_len in 1..line.len {
        // Optimization: Reject long patterns early to avoid copying
        if pattern_len >= PREFILTER_WINDOW && line.len >= pattern_len + PREFILTER_WINDOW {
            let passes = prefilter(line, pattern_len);
            if !passes { continue; }
        }
        if matches_period(line, pattern_len) {
            return pattern_len as Solution;
        }
    }
    line.len as Solution
}

inline fn matches_period(line: u8[:], period: i64) -> bool {
    let pattern: u8[..] = line[..period];
    var start = period;
    while start < line.len {
        let end = min(start + period, line.len);
        let line_chunk = line[start..end];
        let pattern_chunk = pattern[..line_chunk.len];
        for i in line_chunk.len {
            let l = line_chunk[i];
            let p = pattern_chunk[i];
            if p == '?' || l == '?' {
                pattern_chunk[i] = max(p, l); // 'a' > '?'
            } else if p != l {
                return false;
            }
        }
        start += period;
    }
    return true;
}

inline fn prefilter(line: u8[:], period: i64) -> bool {
    let slice1 = line[..PREFILTER_WINDOW];
    let slice2 = line[period..][..PREFILTER_WINDOW];
    for i in slice1.len {
        let l1 = slice1[i];
        let l2 = slice2[i];
        if l1 == '?' || l2 == '?' {
            // ok
        } else if l1 == l2 {
            // ok
        } else {
            return false;
        }
    }
    true
}

//
// BOILERPLATE BELOW
//

struct Input { part: Part, text: u8[:] }
enum Part { One, Two }
enum Error {
    Ok,
    Err { msg: u8[] },
}

fn ::main() {
    let err = day04::run_cli();
    match err {
        Ok => {},
        Err &e => {
            write_stderr(e.msg);
            write_stderr("\n");
            exit(1);
        },
    }
}

fn run_cli() -> Error.. {
    var part_str: u8[>..] = [];
    arg(1, part_str);
    var input_file: u8[>..] = [];
    arg(2, input_file);
    let part, ok = day04::_parse_part(part_str);
    guard ok else {
        return Error.Err { msg: str("Unrecognized argument: ", part_str) };
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        let msg = str("Failed to read ", input_file);
        return Error.Err { msg };
    }
    let input = day04::Input {
        text: input_text, part: part,
    };
    let sol, err = day04::solve(input);
    match err {
        Ok => {
            print(sol);
            return Error.Ok;
        },
        Err &e => {
            let msg = str("Solve failed: ", e.msg);
            return Error.Err { msg };
        },
    }
}

fn _parse_part(part_str: u8[:]) -> Part, bool {
    if part_str == "one" {
        return Part.One, true;
    } else if part_str == "two" {
        return Part.Two, true;
    } else {
        return Part.One, false;
    }
}
