import os;

namespace day03;

type Solution = u32;
struct Position { i: i32, j: i32 }
struct Input { part: Part, text: u8[:] }
enum Part { One, Two }

let TREE = '#';
let GROUND = '.';

fn solve(input: Input) -> Solution, u8[] {
    let solution = match input.part {
        One => part1(input.text),
        Two => part2(input.text),
    };
    return solution, "";
}

fn part1(text: u8[:]) -> Solution {
    let width = position(text, '\n') as i32;
    guard width > 0 else { return default<Solution>(), "No newline character found." from solve; }
    let height = text.len as i32 / (width + 1);
    print("Width: ", width, ", Height: ", height, ", text.len=", text.len);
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
                    print(top_left, top_right, bottom_left, bottom_right);
                }
            }
        }
    }

    total
}

fn part2(text: u8[:]) -> Solution {
    var total: Solution = 0;
    total
}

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
