import math;
import os;
import std;
import day01;
import day02;
import day03;
import day04;
import day05;
import day06;
import day08;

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
let default_reps:   u64 = 100;
let default_warmup: u64 = 100;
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
            let err = match err {
                Ok => "",
                Err &err => err.msg,
            };
            return sol, err
        },
        4 => {
            let sol, err = day04::solve(day04::Input {
                part: match part {
                    One => day04::Part.One,
                    Two => day04::Part.Two,
                },
                text: text,
            });
            let err = match err {
                Ok => "",
                Err &err => err.msg,
            };
            return sol, err
        },
        5 => {
            let sol, err = day05::solve(day05::Input {
                part: match part {
                    One => day05::Part.One,
                    Two => day05::Part.Two,
                },
                text: text,
            });
            let err = match err {
                Ok => "",
                Err &err => err.msg,
            };
            return sol, err
        },
        6 => {
            let sol, err = day06::solve(day06::Input {
                part: match part {
                    One => day06::Part.One,
                    Two => day06::Part.Two,
                },
                text: text,
            });
            let err = match err {
                Ok => "",
                Err &err => err.msg,
            };
            return parse_uint(sol) as u32, err
        },
        8 => {
            let sol, err = day08::solve(day08::Input {
                part: match part {
                    One => day08::Part.One,
                    Two => day08::Part.Two,
                },
                text: text,
            });
            let err = match err {
                Ok => "",
                Err &err => err.msg,
            };
            var sink: u32 = 1;
            for c in sol { sink += c; }
            return sink, err
        },
        7, 9, 10..13 => {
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
    print("Mean: ", mean_str, ", Stddev: ", stddev_str, ", Stderr: ", stderr_str);
}

fn pow10(n: i64) -> i64 {
    var p = 1;
    for _ in n { p *= 10; }
    return p;
}

fn digit_count(n: i64) -> i64 {
    var digits = 1;
    var rest = n;
    while rest >= 10 {
        rest /= 10;
        digits += 1;
    }
    return digits;
}

fn zero_pad(v: i64, width: i64) -> u8[] {
    let text = str(v);
    var zeros: u8[>..] = [];
    for _ in (width - text.len) { zeros.push('0'); }
    return str(zeros, text);
}

fn human_friendly_time(ns: i64, k: i64 = 4) -> u8[] {
    if ns < pow10(k - 1) { return str(ns, " ns"); }

    let digits = digit_count(ns);
    var exponent = digits - k;
    let scale = pow10(exponent);
    var significant = ns / scale;
    if (ns % scale) * 2 >= scale { significant += 1; }
    if significant >= pow10(k) {
        significant /= 10;
        exponent += 1;
    }

    let magnitude = exponent + k - 1;
    var unit_index = magnitude / 3;
    if unit_index > 3 { unit_index = 3; }
    let shift = exponent - 3 * unit_index;
    let unit = if unit_index == 0 { "ns" } else if unit_index == 1 { "μs" } else if unit_index == 2 { "ms" } else { "s" };

    if shift >= 0 {
        var zeros: u8[>..] = [];
        for _ in shift { zeros.push('0'); }
        return str(significant, zeros, " ", unit);
    } else {
        let fractional_digits = -shift;
        let divisor = pow10(fractional_digits);
        let whole = significant / divisor;
        let fraction = significant % divisor;
        return str(whole, ".", zero_pad(fraction, fractional_digits), " ", unit);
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
    let argc = arg_count();
    guard argc >= 3 else {
        return default<Command>(), usage();
    }

    var day_text: u8[>..] = [];
    arg(1, day_text);
    let day, day_ok = parse_uint(day_text);
    guard day_ok && 1 <= day && day <= 12 else {
        return default<Command>(), str("Invalid day: ", day_text, "\n", usage());
    }

    var parts_text: u8[>..] = [];
    arg(2, parts_text);
    let parts, parts_ok = parse_parts(parts_text);
    guard parts_ok else {
        return default<Command>(), str("Invalid parts: ", parts_text, "\n", usage());
    }

    var reps:   u64 = default_reps;
    var warmup: u64 = default_warmup;
    var i:      i64 = 3;
    while i < argc {
        var text: u8[>..] = [];
        arg(i, text);
        if text == "--reps" || starts_with(text, "--reps=") {
            var value_text: u8[>..] = [];
            if text == "--reps" {
                guard i + 1 < argc else {
                    return default<Command>(), str("Missing value for ", text, "\n", usage());
                };
                arg(i + 1, value_text);
                i += 2;
            } else {
                value_text.append(text[7..]);
                i += 1;
            }
            let value, err = parse_reps(value_text);
            guard err == "" else { return default<Command>(), str(err, "\n", usage()); }
            reps = value;
        } else if text == "--warmup" || starts_with(text, "--warmup=") {
            var value_text: u8[>..] = [];
            if text == "--warmup" {
                guard i + 1 < argc else {
                    return default<Command>(), str("Missing value for ", text, "\n", usage());
                };
                arg(i + 1, value_text);
                i += 2;
            } else {
                value_text.append(text[9..]);
                i += 1;
            }
            let value, err = parse_warmup(value_text);
            guard err == "" else { return default<Command>(), str(err, "\n", usage()); }
            warmup = value;
        } else if starts_with(text, "--") {
            return default<Command>(), str("Unknown option: ", text, "\n", usage());
        } else {
            return default<Command>(), str("Unexpected argument: ", text, "\n", usage());
        }
    }

    return Command {
        day:    day as u8,
        parts:  parts,
        reps:   reps,
        warmup: warmup,
    }, "";
}

fn parse_reps(text: u8[:]) -> u64, u8[] {
    let value, ok = parse_uint(text);
    guard ok && value > 0 else {
        return 0, str("Invalid reps: ", text);
    }
    return value, "";
}

fn parse_warmup(text: u8[:]) -> u64, u8[] {
    let value, ok = parse_uint(text);
    guard ok else {
        return 0, str("Invalid warmup: ", text);
    }
    return value, "";
}

fn parse_parts(text: u8[:]) -> Parts, bool {
    if text == "one" {
        return Parts.One, true;
    } else if text == "two" {
        return Parts.Two, true;
    } else if text == "both" {
        return Parts.Both, true;
    } else {
        return Parts.Both, false;
    }
}

fn usage() -> u8[] {
    return str(
        "Usage: bench <day> <parts> [--reps N] [--warmup N]\n",
        "  day     1-12\n",
        "  parts   one, two, or both\n",
        "  reps    timed runs (default ", str(default_reps), ")\n",
        "  warmup  warmup runs (default ", str(default_warmup), ")",
    );
}

// No-op external consumer to ensure input isn't optimized away.
extern fn black_box(x: u64) = "bench_black_box";
