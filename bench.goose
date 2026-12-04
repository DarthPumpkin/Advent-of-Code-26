import math;
import os;
import day01;
import day02;
import day03;

namespace bench;

struct Command {
    day:    u8,
    parts:  Parts,
    reps:   u64,
    warmup: u64,
}
enum Part { One, Two }
enum Parts {
    One, Two, Both,
}
struct Statistics {
    mean_ns:   i64,
    stddev_ns: i64,
    stderr_ns: i64,
}

fn ::main() {
    let cmd, err = bench::parse_cli();
    guard err == "" else {
        print(err);
        return;
    }
    let err = bench::run(cmd);
    guard err == "" else {
        print(err);
        return;
    }
}

fn run(cmd: Command) -> u8[] {
    if cmd.parts == Parts.One || cmd.parts == Parts.Both {
        let stats, err = run_part(cmd.day, Part.One, cmd.warmup, cmd.reps);
        guard err == "" else { return err; }
        print("Part 1:");
        print_statistics(stats);
    }
    if cmd.parts == Parts.Two || cmd.parts == Parts.Both {
        let stats, err = run_part(cmd.day, Part.Two, cmd.warmup, cmd.reps);
        guard err == "" else { return err; }
        print("Part 2:");
        print_statistics(stats);
    }
    ""
}

fn run_part(day: u8, part: Part, warmup: u64, reps: u64) -> Statistics, u8[] {
    let text, ok = read(day);
    guard ok else { return default<Statistics>(), text };
    var sink: u32 = 0;
    for _ in warmup {
        let sol, err = solve_part(day, part, text);
        guard err == "" else { return default<Statistics>(), err; }
        sink += sol;
    }
    var measurements: i64[>..] = [];
    for _ in reps {
        let tic = clock_ns();
        let sol, err = solve_part(day, part, text);
        let toc = clock_ns();
        guard err == "" else { return default<Statistics>(), err; }
        sink += sol;
        measurements.push(toc - tic);
    }
    black_box(sink);
    return estimate_statistics(measurements), []
}

fn solve_part(day: u8, part: Part, text: u8[:]) -> u32, u8[] {
    match day {
        1 => {
            let sol, err = day01::solve(day01::Input {
                part: match part {
                    One => day01::Part.One,
                    Two => day01::Part.Two,
                },
                text: text,
            });
            return sol, err
        },
        2 => {
            let sol, err = day02::solve(day02::Input {
                part: match part {
                    One => day02::Part.One,
                    Two => day02::Part.Two,
                },
                text: text,
            });
            return sol, err
        },
        3 => {
            let sol, err = day03::solve(day03::Input {
                part: match part {
                    One => day03::Part.One,
                    Two => day03::Part.Two,
                },
                text: text,
            });
            return sol, err
        },
        4..12 => {
            return 0, "Not implemented yet"
        },
        _ => {
            return 0, str("Not a valid day: ", str(day))
        },
    }
}

fn estimate_statistics(measurements_ns: i64[:]) -> Statistics {
    let reps = measurements_ns.len;
    let total_ns = sum(measurements_ns);
    let mean_f64: f64 = total_ns as f64 / reps;
    let stddev_f64 = if reps > 1 {
        var variance: f64 = 0;
        for x in measurements_ns {
            let diff = mean_f64 - x;
            variance += (diff * diff) / (reps - 1);
        }
        sqrt(variance)
    } else { 0 };
    let stderr_f64 = stddev_f64 / sqrt(reps as f64);
    Statistics {
        mean_ns:   mean_f64 as i64,
        stddev_ns: stddev_f64 as i64,
        stderr_ns: stderr_f64 as i64,
    }
}

fn print_statistics(stats: Statistics) {
    let mean_str = human_friendly_time(stats.mean_ns);
    let stddev_str = human_friendly_time(stats.stddev_ns);
    let stderr_str = human_friendly_time(stats.stderr_ns);
    print(stats);
    print("Mean: ", mean_str, ", Stddev: ", stddev_str, ", Stderr: ", stderr_str);
}

fn human_friendly_time(ns: i64) -> u8[] {
    let million = 1000 * 1000;
    let billion = 1000 * 1000 * 1000;
    if ns >= billion {
        let ms = ns / million % 1000;
        let s = ns / billion;
        return str(s, ".", ms, " s");
    } else if ns >= million {
        let us = ns / 1000 % 1000;
        let ms = ns / million;
        return str(ms, ".", us, " ms");
    } else if ns >= 1000 {
        let us = ns / 1000;
        let us_str = str(us);
        let ns_extra = ns % 1000;
        let extra_digits = 3 - us_str.len;
        let ns_str = str(ns_extra);
        let ns_str = ns_str[..extra_digits];
        return str(us, ".", ns_str, " μs");
    } else {
        return str(ns, " ns");
    }
}

fn read(day: u8) -> u8[], bool {
    let input_path = resolve_input_path(day);
    var text: u8[>..] = [];
    let ok = read_file(input_path, text);
    guard ok else {
        return str("Error reading file ", input_path), false;
    }
    return text, true;
}

fn resolve_input_path(day: u8) -> u8[] {
    let day_str = if day < 10 {
        str("0", str(day))
    } else {
        str(day)
    };
    str("data/", day_str, "/input.txt")
}

fn parse_cli() -> Command, u8[] {
    return Command {
        day:    3,
        parts:  bench::Parts.Both,
        reps:   10,
        warmup: 10,
    }, ""
}

// No-op external consumer to ensure input isn't optimized away.
extern fn black_box(x: u64) = "bench_black_box";
