// Advent of Code 2026, Day 11
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day11.goose -- one input.txt
//  goose run day11.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 11 both
//
import math;
import os;

namespace day11;

type Solution = i64;
struct Instruction {
    term: Solution,
    sign: Sign,
    cond: Condition,
}
enum Condition {
    None,
    GreaterThan { x: Solution },
    LessThan { x: Solution },
}
enum Sign {
    Pos,
    Neg,
}

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    let instructions: Instruction[>..] = [];
    each_split(text[..text.len - 1], '\n') { line =>
        let words = line[6..].words();
        let sign = if words[0] == "acc" { Sign.Pos } else { Sign.Neg };
        let term = match sign {
            Pos => {
                let term, ok = parse_int(words[2]);
                assert(ok);
                term as Solution
            },
            Neg => {
                let term, ok = parse_int(words[0]);
                assert(ok);
                term as Solution
            },
        };
        let condition: Condition = if words.len > 3 {
            let x = parse_int(words[6]) as Solution;
            if words[5] == "<" {
                Condition.LessThan { x }
            } else { Condition.GreaterThan { x } }
        } else { Condition.None };
        instructions.push(Instruction {
            term,
            sign,
            condition,
        });
    }
    var solution: Solution = 2026;
    match input.part {
        One => {
            for ins in instructions {
                let met = match ins.cond {
                    None => true,
                    GreaterThan g => { solution > g.x },
                    LessThan l => { solution < l.x },
                };
                if met {
                    match ins.sign {
                        Pos => {
                            solution += ins.term;
                        },
                        Neg => {
                            solution = ins.term - solution;
                        },
                    }
                }
            }
        },
        Two => { return default<Solution>(), Error.Err { msg: "Not implemented" } },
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
    let err = day11::run_cli();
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
    let part, ok = day11::_parse_part(part_str);
    guard ok else {
        return Error.Err { msg: str("Unrecognized argument: ", part_str) };
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        let msg = str("Failed to read ", input_file);
        return Error.Err { msg };
    }
    let input = day11::Input {
        text: input_text, part: part,
    };
    let sol, err = day11::solve(input);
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
