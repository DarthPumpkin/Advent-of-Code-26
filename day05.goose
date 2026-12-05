// Advent of Code 2026, Day 5
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day05.goose -- one input.txt
//  goose run day05.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 04 both
//
import os;
import std;
import dictionary;

namespace day05;

type Solution = u32;
enum Button {
    Append { digit: Solution },
    Multiply { digit: Solution },
    Divide { digit: Solution },
    Replace { digit: Solution, with: Solution },
    Octal,
    Backspace,
}

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    let buttons: Button[>..] = [];
    each_word(text) { button_str =>
        let button = parse(button_str);
        buttons.push(button);
    }
    var total: Solution = 0;
    let seen = dictionary<Solution, bool> {};

    match input.part {
        One => {
            for b1 in buttons {
                for b2 in buttons {
                    for b3 in buttons {
                        var num: Solution = 0;
                        for b in [b1, b2, b3] {
                            press(b, num);
                        }
                        let new = seen.insert(num, true);
                        if new {
                            total += num;
                        }
                    }
                }
            }
        },
        Two => {
            var stack: Solution[>..<] = [0];
            while stack.len > 0 {
                let current = stack.pop();
                for b in buttons {
                    var next = current;
                    press(b, next);
                    guard next < 10000;
                    let unseen = seen.insert(next, true);
                    if unseen {
                        total += next;
                        stack.push(next);
                    }
                }
            }
        },
    }
    return total, Error.Ok
}

fn press(b: Button, num: Solution&) {
    match b {
        Append a => {
            num = 10 * num + a.digit;
        },
        Multiply m => {
            num *= m.digit;
        },
        Divide d => {
            num /= d.digit;
        },
        Replace r => {
            let num_str = str(num);
            let c1 = str(r.digit)[0];
            let c2 = str(r.with)[0];
            for &c in num_str {
                if c == c1 { c = c2; }
            }
            num = parse_uint(num_str) as Solution;
        },
        Octal => {
            let num_str: u8[>..] = [];
            format_uint(num_str, num, 8, 0, ' ');
            num = parse_uint(num_str) as Solution;
        },
        Backspace => {
            num /= 10;
        },
    }
}

fn parse(button_str: u8[:]) -> Button {
    let button: Button = if button_str[1] == '*' {
        let digit = parse_digit(button_str[2], 10);
        Button.Multiply { digit: digit as Solution }
    } else if button_str[1] == '/' {
        let digit = parse_digit(button_str[2], 10);
        Button.Divide { digit: digit as Solution }
    } else if button_str.len == 3 {
        let digit = parse_digit(button_str[1], 10);
        Button.Append { digit: digit as Solution }
    } else if button_str[2..4] == "->" {
        let d1 = parse_digit(button_str[1], 10);
        let d2 = parse_digit(button_str[4], 10);
        Button.Replace { digit: d1 as Solution, with: d2 as Solution }
    } else if button_str.len == 5 {
        Button.Octal
    } else if button_str.len == 6 {
        Button.Backspace
    } else {
        print(button_str.len);
        return 0, Error.Err { msg: str("Failed to parse button: ", button_str) } from solve;
    };
    button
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
    let err = day05::run_cli();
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
    let part, ok = day05::_parse_part(part_str);
    guard ok else {
        return Error.Err { msg: str("Unrecognized argument: ", part_str) };
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        let msg = str("Failed to read ", input_file);
        return Error.Err { msg };
    }
    let input = day05::Input {
        text: input_text, part: part,
    };
    let sol, err = day05::solve(input);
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
