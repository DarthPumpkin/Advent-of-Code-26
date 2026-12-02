import os;

type Solution = u32;
struct Input { part: Part, text: u8[:] }
enum Part { One, Two }

let sequence = "roygbv";

fn solve(input: Input) -> Solution, u8[] {
    let solution = match input.part {
        One => part1(input.text),
        Two => part2(input.text),
    };
    return solution, "";
}

fn part1(text: u8[:]) -> Solution {
    var total:       Solution = 0;
    var current_pos: i64      = 0;
    for c in text {
        guard 'a' <= c && c <= 'z' else { break };
        let next_pos = position(sequence, c);
        guard next_pos >= 0 else { return 0, str("Unknown character: ", [c]) from solve; }
        var dist = (next_pos - current_pos) % sequence.len;
        if dist == 0 { dist = sequence.len; }
        total += dist as Solution;
        current_pos = next_pos;
    }
    total
}

fn part2(text: u8[:]) -> Solution {
    return 0, "Not implemented" from solve;
}

fn main() {
    var part_str: u8[>..] = [];
    arg(2, part_str);
    var input_file: u8[>..] = [];
    arg(3, input_file);
    let part, ok = parse_part(part_str);
    guard ok else {
        write_stderr(str("Unrecognized argument: ", part_str, "\n"));
        return;
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        write_stderr(str("Failed to read ", input_file, "\n"));
        return;
    }
    let input = Input {
        text: input_text, part: part,
    };
    let sol, err = solve(input);
    guard err == "" else {
        write_stderr(str("Solve failed: ", err, "\n"));
        return;
    }
    print(sol);
}

fn parse_part(part_str: u8[:]) -> Part, bool {
    if part_str == "one" {
        return Part.One, true;
    } else if part_str == "two" {
        return Part.Two, true;
    } else {
        return Part.One, false;
    }
}
