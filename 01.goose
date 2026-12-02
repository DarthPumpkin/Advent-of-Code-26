import os;

let max_id = 999;
let n_ids = max_id + 1;

type ID = u16; // Max ID is 999, which is less than 2^10
type Count = u16; // Up to 2000 lines in input, which is less than 2^11.
type Solution = u32; // solution is at most (2000/3)^3, which is less than 2^29.
struct Input { part: Part, text: u8[:] }
enum Part { One, Two }

fn solve(input: Input) -> Solution, u8[] {
    let ids: ID[>..] = parse(input.text);
    let counts: Count[n_ids] = [0; n_ids];
    let argsort: ID[n_ids] = [0; n_ids];
    for i in n_ids as Count {
        argsort[i] = i;
    }
    for n in ids {
        counts[n] += 1;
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
    let a = argsort[ijk[0]] as Solution;
    let b = argsort[ijk[1]] as Solution;
    let c = argsort[ijk[2]] as Solution;
    return a * b * c, ""
}

fn parse(input: u8[:]) -> ID[>..] {
    let out: ID[>..] = [];
    var id: ID = 0;
    for c in input {
        if c == '\n' {
            out.push(id);
            id = 0;
        } else if '0' <= c && c <= '9' {
            id = 10 * id + c - '0';
        } else {
            // skip other special characters
        }
    }
    out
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
    var input: u8[>..] = [];
    guard read_file(input_file, input) else {
        write_stderr(str("Failed to read ", input_file, "\n"));
        return;
    }
    let input_ = Input {
        text: input, part: part
    };
    let sol, err = solve(input_);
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
