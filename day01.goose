import os;

namespace day01;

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

    let extrema: ID[3] = match input.part {
        One => extreme_3(counts) { a, b => a > b },
        Two => extreme_3(counts) {
            // smaller wins, but ignore zeros
            a, b => a != 0 && (b == 0 || a < b)
        },
    };
    let a, b, c: Solution = extrema[0], extrema[1], extrema[2];
    return a * b * c, ""
}

// Find the indices of the largest or smallest 3 values in an array.
// `Cmp` is the comparator, e.g., `{ a, b => a > b}` gives the top-3 values.
fn extreme_3<Cmp: fn(Count, Count) -> bool>(counts: Count[n_ids]&) -> ID[3] {
    // extrema[0] is most extreme, extrema[1] is second-most extreme, etc.
    // When there are less than three slots filled,
    // the prefix extrema[..slots_filled] is the valid part.
    var extrema:      ID[3] = [0; 3];
    var slots_filled: u8    = 0;
    for c, id: ID in counts {
        var insertion_index = slots_filled;
        for _: u8 in slots_filled {
            if !Cmp(c, counts[extrema[insertion_index - 1]]) { break; }
            if insertion_index < 3 {
                extrema[insertion_index] = extrema[insertion_index - 1];
            }
            insertion_index -= 1;
        }
        if insertion_index < 3 {
            extrema[insertion_index] = id;
            if slots_filled < 3 {
                slots_filled += 1;
            }
        }
    }
    return extrema;
}

fn ::main() {
    var part_str: u8[>..] = [];
    arg(2, part_str);
    var input_file: u8[>..] = [];
    arg(3, input_file);
    let part, ok = day01::parse_part(part_str);
    guard ok else {
        write_stderr(str("Unrecognized argument: ", part_str, "\n"));
        return;
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        write_stderr(str("Failed to read ", input_file, "\n"));
        return;
    }
    let input = day01::Input {
        text: input_text, part: part,
    };
    let sol, err = day01::solve(input);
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
