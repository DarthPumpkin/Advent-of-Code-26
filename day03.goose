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
                    let side = top_right.j - top_left.j;
                    for k in (j + 1)..trees.len {
                        let bottom_left = trees[k];
                        if bottom_left.i < top_left.i + side { continue; }
                        if bottom_left.i > top_left.i + side { break; }
                        if bottom_left.j != top_left.j { continue; }
                        for l in (k + 1)..trees.len {
                            let bottom_right = trees[l];
                            guard bottom_left.i == bottom_right.i else { break; }
                            guard top_right.j == bottom_right.j else { continue; }
                            total += 1;
                        }
                    }
                }
            }
        },
        Two => {
            let seen = dictionary<Position[4], bool> {}; // avoid duplicates
            for p1, i1 in trees {
                for i2 in (i1 + 1)..trees.len {
                    let p2 = trees[i2];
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
                    guard min_i >= 0 && min_j >= 0
                        && max_i < width && max_j < width
                    else { continue; }
                    let square = [p1, p2, p3, p4];
                    sort(square) { p, q =>
                        if p.i != q.i { p.i < q.i } else { p.j < q.j }
                    };
                    let new = seen.insert(square, true);
                    guard new else { continue; }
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

fn ::hash(p: day03::Position) -> u64 {
    hash_combine(::hash(p.i), ::hash(p.j))
}

fn ::hash(p4: day03::Position[:]) -> u64 {
    var h = hash(p4[0]);
    h = hash_combine(h, hash(p4[1]));
    h = hash_combine(h, hash(p4[2]));
    h = hash_combine(h, hash(p4[3]));
    h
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
