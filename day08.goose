// Advent of Code 2026, Day 8
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day08.goose -- one input.txt
//  goose run day08.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 08 both
//
import dictionary;
import math;
import os;
import std;

namespace day08;

type Solution = u8[];

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    let words = words(text);
    let seed = words[1];
    let start = parse_uint(words[4]);
    let len = parse_uint(words[7]);

    // For derivation, see day08.typ
    // One-based index arithmetic throughout.
    // Conversion two zero-based only at the very end.
    // let pass_start = start + 100000000000000 + 1;
    let pass_start = match input.part {
        One => start,
        Two => start + 100000000000000,
    };
    let extension_starts: i64[>..] = [seed.len];
    let max_k:            i64      = (pass_start + len - 1) as i64;
    let solution:         u8[>..]  = [];
    for k in pass_start..pass_start + len {
        var k = k as i64;
        while k > seed.len {
            let base = 8 * (k - seed.len) + 1;
            // f64 cannot represent integers greater than 2^53 exactly
            assert(base <= (1 << 53));
            let root = sqrt(base as f64);
            let n_extensions = ceil(0.5 * (root - 1)) as i64;
            let ext_start = seed.len + n_extensions * (n_extensions - 1) / 2 + 1;
            let offset = k - ext_start;
            k = 2 * n_extensions - 1 - offset;
        }
        solution.push(seed[k - 1]);
    }
    return solution, Error.Ok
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
    let err = day08::run_cli();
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
    let part, ok = day08::_parse_part(part_str);
    guard ok else {
        return Error.Err { msg: str("Unrecognized argument: ", part_str) };
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        let msg = str("Failed to read ", input_file);
        return Error.Err { msg };
    }
    let input = day08::Input {
        text: input_text, part: part,
    };
    let sol, err = day08::solve(input);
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
