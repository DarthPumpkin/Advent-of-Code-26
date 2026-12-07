// Advent of Code 2026, Day 6
// Solution in Goose v2026.4
//
// Run standalone:
//  goose run day06.goose -- one input.txt
//  goose run day06.goose -- two input.txt
//
// Or as a benchmark:
//  ./build_bench.sh && ./bench 06 both
//
import dictionary;
import math;
import os;
import std;

namespace day06;

type Solution = u8[];
type NodeId = u16;
struct Position { x: i8, y: i8 }
let MAX_NODES = 2048;
struct State { node_id: NodeId, dist: i8 }

fn hash(pos: Position) -> u64 {
    hash_combine(::hash(pos.x), ::hash(pos.y))
}

fn solve(input: Input) -> Solution, Error.. {
    let text = input.text;
    let adjacency: NodeId[..4][MAX_NODES] = [[]; MAX_NODES];
    each_word(input.text) { line =>
        let hyphen_idx = line.position('-');
        guard hyphen_idx > 0;
        let a = parse_uint(line[..hyphen_idx]) as NodeId;
        each_split(line[hyphen_idx + 1..], ',') { digits =>
            let b = parse_uint(digits) as NodeId;
            adjacency[a].push(b);
            adjacency[b].push(a);
        }
    }
    var num_nodes = 0;
    var max_id = 0;
    for node_id in 0..MAX_NODES {
        let degree = adjacency[node_id].len;
        if degree > 0 {
            num_nodes += 1;
            max_id = max(node_id, max_id);
        }
    }
    let side_len = isqrt(num_nodes);
    guard side_len * side_len == num_nodes else {
        return "", Error.Err { msg: str("Non-square graph: ", side_len, ", ", num_nodes) }
    }
    let side_len = side_len as i8;
    guard side_len % 2 == 1 else {
        return "", Error.Err { msg: str("Even side length: ", side_len) };
    }
    match input.part {
        // Assume that it's a full square grid graph:
        // - corners have degree 2,
        // - outer edges have degree 3,
        // - inner nodes have degree 4.
        // The sides must have odd length so the center exists uniquely.
        // The solution is to recursively remove the nodes of degree 2 and 3 until only the
        // center node remains.
        One => {
            let removed = [false; MAX_NODES];
            var cur_queue:  NodeId[>..] = [];
            var next_queue: NodeId[>..] = [];
            for e, node_id: NodeId in adjacency {
                if node_id > max_id { break;    }
                if e.len < 4 { cur_queue.push(node_id); }
            }
            for i in side_len / 2 {
                while cur_queue.len > 0 {
                    let node_id = cur_queue.pop();
                    let e = &adjacency[node_id];
                    for neigh in e {
                        if !removed[neigh] && adjacency[neigh].len == 4 {
                            // Next round
                            next_queue.push(neigh);
                        }
                        let pos = position(adjacency[neigh], node_id);
                        adjacency[neigh].remove_at(pos);
                    }
                    e.clear();
                    removed[node_id] = true;
                }
                cur_queue = copy(next_queue);
                next_queue.clear();
            }
            return str(cur_queue[0]), Error.Ok;
        },
        // The coordinate embedding is unique up to rotoreflection and translation.
        // A non-unique embedding can be found by calculating the distances to two
        // non-diagonal corners.
        // Then, we search for the rotoreflection and translation that lines up with
        // the known locations of lights 1, 2 and 3.
        Two => {
            let corners: NodeId[>..] = [];
            for e, node_id: NodeId in adjacency {
                if e.len == 2 { corners.push(node_id); }
            }
            let a = corners[0];
            let dist_a = bfs(adjacency, a);
            // Pick a non-diagonal corner
            let b = if dist_a[corners[1]] == side_len - 1 { corners[1] } else { corners[2] };
            let dist_b = bfs(adjacency, b);
            assert(dist_b[a] == side_len - 1);
            let fixed_ids = [1, 2, 3];
            let fixed_coos = [
                Position { 47, 30 },
                Position { 29, 59 },
                Position { 56, 35 },
            ];
            let wrong_coos: Position[>..] = [];
            for i in fixed_ids.len {
                let id = fixed_ids[i];
                let wrong_x = (dist_a[id] - dist_b[id] + side_len - 1) / 2;
                let wrong_y = dist_a[id] - wrong_x;
                wrong_coos.push(Position { wrong_x, wrong_y });
            }
            for swap_xy in [false, true] {
                for flip_x in [false, true] {
                    for flip_y in [false, true] {
                        var translation: Position = default<Position>();
                        var all_match = true;
                        for i in wrong_coos.len {
                            var transf_coo = wrong_coos[i];
                            transform(transf_coo, swap_xy, flip_x, flip_y);
                            if i == 0 {
                                translation = fixed_coos[i] - transf_coo;
                            } else {
                                transf_coo += translation;
                                if transf_coo != fixed_coos[i] {
                                    all_match = false;
                                    break;
                                }
                            }
                        }
                        if all_match {
                            let wrong_x = (dist_a[2026] - dist_b[2026] + side_len - 1) / 2;
                            let wrong_y = dist_a[2026] - wrong_x;
                            var pos2026 = Position { wrong_x, wrong_y };
                            transform(pos2026, swap_xy, flip_x, flip_y);
                            pos2026 += translation;
                            return str(pos2026.x, ",", pos2026.y), Error.Ok;
                        }
                    }
                }
            }
            return "", Error.Err { msg: "Part 2 failed to find solution" };
        },
    }
}

fn bfs(adjacency: NodeId[..4][:], start: NodeId) -> i8[MAX_NODES] {
    let queue: State[>..]    = [State { start, 0 }];
    let seen:  i8[MAX_NODES] = [-1; MAX_NODES];
    seen[start] = 0;
    var queue_start = 0;
    while queue.len - queue_start > 0 {
        let cur = queue[queue_start];
        queue_start += 1;
        let new_dist = cur.dist + 1;
        for new_id in adjacency[cur.node_id] {
            if seen[new_id] < 0 {
                queue.push(State { new_id, new_dist });
                seen[new_id] = new_dist;
            }
        }
    }
    seen
}

fn transform(transf_coo: Position&, swap_xy: bool, flip_x: bool, flip_y: bool) {
    if swap_xy {
        swap(&transf_coo.x, &transf_coo.y);
    }
    if flip_x {
        transf_coo.x *= -1;
    }
    if flip_y {
        transf_coo.y *= -1;
    }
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
    let err = day06::run_cli();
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
    let part, ok = day06::_parse_part(part_str);
    guard ok else {
        return Error.Err { msg: str("Unrecognized argument: ", part_str) };
    }
    var input_text: u8[>..] = [];
    guard read_file(input_file, input_text) else {
        let msg = str("Failed to read ", input_file);
        return Error.Err { msg };
    }
    let input = day06::Input {
        text: input_text, part: part,
    };
    let sol, err = day06::solve(input);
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
