// Creates a new day and downloads puzzle inputs. This program does not
// import the solutions, so it works even while one of them does not compile.
//
//   goose scaffold.goose -- scaffold <day> [--no-download]
//   goose scaffold.goose -- download <day>

import std;
import os;
import src.aoc.template;
import src.aoc.registry;

// A new day's module. {day} stands for the day's number, {dd} for its two
// digits.
let DAY_TEMPLATE = """
    import .aoc.template;
    namespace day{dd};

    fn part1(input: const u8[:]) -> u8[>..] {
        return aoc::unsolved();
    }

    fn part2(input: const u8[:]) -> u8[>..] {
        return aoc::unsolved();
    }

    // Checks against the examples in data/examples/{dd}-N.txt.
    // Fill in the expected answers as you read the puzzle.
    fn tests(t: aoc::Tests&) {
        let example = aoc::read_example({day}, 1);
        t.check("part 1, example 1", part1(example), "");
        t.check("part 2, example 1", part2(example), "");
    }
    """;

// The source of a new day's module.
fn day_source(day: i64) -> u8[>..] {
    var with_day: u8[>..] = [];
    format_replaced(with_day, DAY_TEMPLATE, "{day}", str(day));
    var s: u8[>..] = [];
    format_replaced(s, with_day, "{dd}", aoc::pad2(day));
    s.push('\n');
    return s;
}

fn scaffold(day: i64, download: bool) {
    let dd = aoc::pad2(day);
    aoc::make_dirs("src");
    aoc::make_dirs("data/examples");

    let module = str("src/day", dd, ".goose");
    if file_exists(module) {
        print("Module ", module, " already exists, left as it is");
    } else {
        guard write_file(module, day_source(day)) else { aoc::fail(str("cannot write ", module)); }
        print("Created module ", module);
    }

    let example = aoc::example_path(day, 1);
    if file_exists(example) {
        print("Example ", example, " already exists, left as it is");
    } else {
        guard write_file(example, "") else { aoc::fail(str("cannot write ", example)); }
        print("Created empty example ", example);
    }

    registry::sync(true);

    if download {
        print("");
        print("Downloading input...");
        aoc::download_input(day);
    }
    print("---");
    print("Type `goose aoc.goose -- day ", day, "` to run your solution, `goose aoc.goose -- test ", day, "` to test it.");
    print("Put the puzzle's examples in data/examples/", dd, "-1.txt, ", dd, "-2.txt, ...");
}

fn main() {
    let a = args();
    guard a.len >= 3 else { aoc::usage(); }
    let command = a[1];
    let day = aoc::parse_day(a[2]);
    if command == "scaffold" {
        var download = true;
        for x in a[3..] {
            if x == "--no-download" { download = false; } else { aoc::fail(str("unknown option ", x)); }
        }
        scaffold(day, download);
    } else if command == "download" {
        if !aoc::download_input(day) { exit(1); }
    } else {
        aoc::usage();
    }
}
