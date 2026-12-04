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

type Solution = u32;
struct Position { i: i32, j: i32 }

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    var total: Solution = 0;
    match input.part {
        One => {
            let line: u8[>..] = [];
            for c in text {
                if c == '\n' {
                    guard line.len > 0 else {
                        return 0, Error.Err { msg: "Empty line" };
                    }
                    let line_sol = solve_line(line);
                    total += line_sol;
                    line.clear();
                } else {
                    line.push(c);
                }
            }
        },
        Two => {
            let line: u8[>..] = [];
            for c in text {
                if c == '\n' {
                    //skip
                } else {
                    line.push(c);
                }
            }
            total = solve_line(line);
        },
    }
    return total, Error.Ok
}

fn solve_line(line: u8[:]) -> Solution {
    for pattern_len in 1..line.len {
        let pattern: u8[>..] = [];
        pattern.push_n('?', pattern_len);
        var start = 0;
        var success = true;
        while success && start < line.len {
            let end = start + min(pattern_len, line.len - start);
            for l, i in line[start..end] {
                if pattern[i] == '?' || l == '?' {
                    pattern[i] = max(pattern[i], l);
                } else if pattern[i] == l {
                    // Ok.
                } else {
                    success = false;
                    break;
                }
            }
            start += pattern_len;
        }
        if success {
            return pattern_len as Solution;
        }
    }
    line.len as Solution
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
