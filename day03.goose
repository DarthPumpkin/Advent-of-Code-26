// Advent of Code 2026, Day 3
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day03.goose -- one input.txt
//  goose run day03.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 03 both
//
import dictionary;
import os;
import std;

namespace day03;

let TREE = '#';
let GROUND = '.';

type Solution = u32;
struct Position { i: i32, j: i32 }

fn solve(input: Input) -> Solution, u8[] {
    let text = input.text;
    let width = position(text, '\n') as i32;
    guard width > 0 else { return default<Solution>(), "No newline character found." from solve; }
    let height = text.len as i32 / (width + 1);
    let trees: Position[>..] = [];
    for i: i32 in height {
        let row_start = i * (width + 1);
        let row_end = row_start + width;
        for c, j in text[row_start..row_end] {
            if (c == TREE) {
                trees.push(Position { i: i, j: j as i32 });
            }
        }
    }

    var total: Solution = 0;
    match input.part {
        One => {
            for i in trees.len {
                let top_left = trees[i];
                for j in (i + 1)..trees.len {
                    let top_right = trees[j];
                    guard top_left.i == top_right.i else { break; };
                    let side_len = top_right.j - top_left.j;
                    let bottom_i = top_right.i + side_len;
                    guard bottom_i < height else { break; }
                    let left_j = top_left.j;
                    let right_j = top_right.j;
                    let bottom_left = Position {
                        i: bottom_i,
                        j: left_j,
                    };
                    let bottom_right = Position {
                        i: bottom_i,
                        j: right_j,
                    };
                    let offset3 = bottom_i * (width + 1) + left_j;
                    let offset4 = bottom_i * (width + 1) + right_j;
                    if text[offset3] == TREE && text[offset4] == TREE {
                        total += 1;
                    }
                }
            }
        },
        Two => {
            // Dedup is handled by canonicalizing node order: the first node is the one that
            // appears first in the text buffer; the second node is the one that is down-or-equal
            // and strictly to the right of the first node; the remaining nodes follow in clockwise
            // order.
            for p1, i1 in trees {
                for i2 in (i1 + 1)..trees.len {
                    let p2 = trees[i2];
                    guard p2.j > p1.j else { continue; }
                    // Clockwise rotations of (p2 - p1)
                    let di = p2.i - p1.i;
                    let dj = p2.j - p1.j;
                    let p3 = Position {
                        i: p2.i + dj,
                        j: p2.j - di,
                    };
                    let p4 = Position {
                        i: p3.i - di,
                        j: p3.j - dj,
                    };
                    let min_i = min(p3.i, p4.i);
                    let max_i = max(p3.i, p4.i);
                    let min_j = min(p3.j, p4.j);
                    let max_j = max(p3.j, p4.j);
                    let in_bounds = min_i >= 0 && min_j >= 0
                        && max_i < height && max_j < width;
                    guard in_bounds else { continue; }
                    let offset3 = p3.i * (width + 1) + p3.j;
                    let offset4 = p4.i * (width + 1) + p4.j;
                    if text[offset3] == TREE && text[offset4] == TREE {
                        total += 1;
                    }
                }
            }
        },
    }

    return total, ""
}

struct Input { part: Part, text: u8[:] }
enum Part { One, Two }

fn ::main() {
    var part_str: u8[>..] = [];
    arg(1, part_str);
    var input_file: u8[>..] = [];
    arg(2, input_file);
    let part, ok = day03::_parse_part(part_str);
    guard ok else {
        write_stderr(str("Unrecognized argument: ", part_str, "\n"));
        return;
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        write_stderr(str("Failed to read ", input_file, "\n"));
        return;
    }
    let input = day03::Input {
        text: input_text, part: part,
    };
    let sol, err = day03::solve(input);
    guard err == "" else {
        write_stderr(str("Solve failed: ", err, "\n"));
        return;
    }
    print(sol);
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
