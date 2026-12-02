import os;

let max_id = 999;
let n_ids = max_id + 1;

type ID = u16; // Max ID is 999, which is less than 2^10
type Count = u16; // Up to 2000 lines in input, which is less than 2^11.
type Solution = u32; // solution is at most (2000/3)^3, which is less than 2^29.
struct Input { part: Part, text: u8[:] }
enum Part { One, Two }

fn solve(input: Input) -> Solution, u8[] {
    let counts: Count[n_ids] = [0; n_ids];
    var current_id: ID = 0;
    for c in input.text {
        if c == '\n' {
            counts[current_id] += 1;
            current_id = 0;
        } else if '0' <= c && c <= '9' {
            current_id = 10 * current_id + c - '0';
        } else {
            // skip other special characters
        }
    }

    let argsort: ID[n_ids] = [0; n_ids];
    for i in n_ids as Count {
        argsort[i] = i;
    }
    sort(argsort) {
        i, j => counts[i] < counts[j]
    };
    let ijk = match input.part {
        One => [n_ids - 1, n_ids - 2, n_ids - 3],
        Two => {
            var start = 0;
            while counts[argsort[start]] == 0 {
                start += 1;
            }
            [ start, start + 1, start + 2 ]
        }
    };
    let a: Solution = argsort[ijk[0]];
    let b: Solution = argsort[ijk[1]];
    let c: Solution = argsort[ijk[2]];
    return a * b * c, ""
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
        text: input_text, part: part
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
