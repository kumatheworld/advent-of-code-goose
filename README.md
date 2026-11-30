# advent-of-code-goose

Solutions for [Advent of Code](https://adventofcode.com/) in [Goose](https://aardappel.github.io/goose/).

Note: This template is adapted from
[kumatheworld/advent-of-code-haskell](https://github.com/kumatheworld/advent-of-code-haskell),
which is in turn inspired by
[fspoettel/advent-of-code-rust](https://github.com/fspoettel/advent-of-code-rust).
Goose adaptation created with assistance from Kiro.

## Template setup

This template supports macOS and Linux (on Windows, use WSL); it has been
tested on macOS arm64 and Debian x64. It needs
`goose` and `curl` on your `PATH`.

### 📝 Create your repository

1. Clone this repository to your computer.
2. If you are solving a previous year's Advent of Code, change the year in
   `.aoc-year`. Setting `AOC_YEAR` in the environment overrides it for a
   single command.

### 💻 Set up Goose

1. Install Goose: `brew install goose-lang` (or build it from
   [source](https://github.com/aardappel/goose)).
2. Check the toolchain: `goose toolchain`. A C compiler is needed only for
   `--release` builds; plain runs use Goose's bundled in-process backend.
3. (optional) Set up your editor with `goose lsp`; see `goose help` and the
   Goose docs for editor integration.

### 🔑 Set up the session cookie

To download puzzle inputs and submit answers, you need your Advent of Code
session cookie:

1. Log in to [Advent of Code](https://adventofcode.com/).
2. Open the browser DevTools (F12) → Application/Storage → Cookies.
3. Copy the value of the `session` cookie.
4. Save it to `session.cookie` in the project root. This file is gitignored.

The cookie is passed to `curl` on its standard input, so it never appears
on a command line or in another file.

✨ You can start solving puzzles now! See the Usage section below.

## Usage

All commands go through `aoc.goose`, which runs one of the two programs
`scaffold.goose` or `solve.goose` from the repository's directory. It works
from any directory (`goose path/to/aoc.goose -- day 1`). Run it with no
command for a summary. You can also run the two programs directly from the
repository root, for example `goose solve.goose -- day 1`.

Goose has no `#!` line support, so the command is always
`goose aoc.goose -- <command>`. A shell alias shortens it:

```sh
alias aoc='goose ~/path/to/advent-of-code-goose/aoc.goose --'
```

### ➡️ Scaffold a new day

```sh
# Creates files and downloads the input
goose aoc.goose -- scaffold 1

# output:
# Created module src/day01.goose
# Created empty example data/examples/01-1.txt
# Updated day registry src/days.goose
#
# Downloading input...
# Downloaded input for day 1 to data/inputs/01.txt
# ---
# Type `goose aoc.goose -- day 1` to run your solution, `goose aoc.goose -- test 1` to test it.
# Put the puzzle's examples in data/examples/01-1.txt, 01-2.txt, ...
```

This creates:

- the solution module `src/day01.goose`, in namespace `day01`, with
  `part1`, `part2` and `tests`;
- an empty example file `data/examples/01-1.txt`;
- the downloaded input `data/inputs/01.txt`.

It also regenerates `src/days.goose`, the registry that the `day`, `all`,
`test` and `submit` commands dispatch through. Don't edit that file:
`aoc.goose` rebuilds it from the `src/dayDD.goose` files whenever they
change, so you can also add, rename or delete a day module by hand.

Use `goose aoc.goose -- scaffold 1 --no-download` to skip the download, and
`goose aoc.goose -- download 1` to download an input on its own. An existing input is
never overwritten.

### ➡️ Run solutions for a day

```sh
goose aoc.goose -- day 1

# output:
# Part 1: 42 (1.3ms)
# Part 2: (unsolved)
```

A part function takes the input and returns its answer as text, so numbers
and strings are handled alike. Return `aoc::answer(n)` for a number or a
string, and `aoc::unsolved()` (an empty answer, like `Nothing`) for a part
you haven't solved yet:

```goose
fn part1(input: const u8[:]) -> u8[>..] {
    var total = 0;
    each_split(input, '\n') {
        let n, ok = parse_int(trim(it));
        if ok { total += n; }
    };
    return aoc::answer(total);
}
```

### ➡️ Submit solutions

```sh
# Compute the answer with your solution and submit it
goose aoc.goose -- submit 1 1   # day 1, part 1
goose aoc.goose -- submit 1 2   # day 1, part 2

# Or give the answer yourself
goose aoc.goose -- submit 1 1 42
```

Without an answer, `submit` reads the day's input, runs `part1` or `part2`,
and submits the result. It prints the site's reply ("That's the right
answer!", "That's not the right answer", "You gave an answer too
recently", ...) and exits with status 1 unless the answer was accepted.

Each wrong answer locks you out for a minute or more, so `submit` keeps
every answer the site judged in `data/submissions.txt` (gitignored) and
refuses, without contacting the site, an answer that can't be right:

- one already submitted for that part;
- a number not above an answer that was "too low", or not below one that
  was "too high";
- any answer for a part already solved.

```sh
goose aoc.goose -- submit 1 1 99
# error: not submitting: 99 is not more than 100, which was too low
# (delete its line from data/submissions.txt to submit anyway)
```

### ➡️ Run all solutions

```sh
goose aoc.goose -- all

# output:
# ----------
# | Day 01 |
# ----------
# Part 1: 42 (1.3ms)
# Part 2: 42 (2.1ms)
#
# <...other days...>
```

### ➡️ Run tests

```sh
# Run all tests
goose aoc.goose -- test

# Run tests for a specific day
goose aoc.goose -- test 1
```

Tests live in each day's module, in its `tests` function:

```goose
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(1, 1);   // data/examples/01-1.txt
    t.check("part 1, example 1", part1(example), "42");
    t.check("part 2, example 1", part2(example), "");
    let example2 = aoc::read_example(1, 2);  // data/examples/01-2.txt
    t.check("part 2, example 2", part2(example2), "7");
}
```

Use `data/examples/DD-1.txt`, `DD-2.txt`, ... when a puzzle has several
examples. A new day's tests expect `""` (unsolved), so they pass until you
fill in the expected answers. The `test` command exits with status 1 if any
check fails.

### ➡️ Build optimized solutions

Plain runs compile in-process with TinyCC, which starts fast but generates
slower code. Add `--release` to `day`, `all`, `test` or `submit` to build
`build/solve` with your C compiler at `-O2` and run that instead. It is
rebuilt only when a `.goose` or `.build` file is newer than it:

```sh
goose aoc.goose -- day 1 --release
```

### ➡️ Format code

```sh
goose format src aoc.goose scaffold.goose solve.goose
```

## Project structure

```
advent-of-code-goose/
├── aoc.goose            # Command shortcuts (goose aoc.goose -- <command>)
├── scaffold.goose       # scaffold and download; does not import the solutions
├── solve.goose          # day, all, test and submit
├── aoc.build            # Sidecars: which C library to open on Linux
├── scaffold.build
├── solve.build
├── src/
│   ├── aoc/
│   │   ├── template.goose  # Shared helpers: inputs, answers, tests, the website
│   │   └── registry.goose  # Generates days.goose from the day modules
│   ├── days.goose       # Generated day registry
│   ├── day01.goose      # Day 1 solution
│   └── ...
├── data/
│   ├── submissions.txt  # Answers the site judged (gitignored)
│   ├── inputs/          # Puzzle inputs (gitignored)
│   │   ├── 01.txt
│   │   └── ...
│   └── examples/
│       ├── 01-1.txt
│       └── ...
└── .aoc-year            # The puzzle year
```

`scaffold.goose` does not import the solutions, so you can scaffold and
download a new day even while another day's code doesn't compile.

Files under `src/` import each other with relative imports
(`import .aoc.template;`), so each of them also checks on its own. Your
editor's Goose language server needs no project configuration: open any
file and its errors are right.

The three programs stay at the root because Goose resolves `import src.x;`
from the program's own folder and cannot import from a parent folder.

Goose has no HTTP client, so `src/aoc/template.goose` runs `curl` through
the C library's `popen`, bound with an `extern "c"` block. `aoc.goose`
starts the other programs with `system`, quoting every argument for the
shell. No C code needs to be compiled for that.

## Useful parts of the standard library

- `std`: `split`, `each_split`, `words`, `trim`, `parse_int`, `sort`,
  `map`/`filter`/`fold`, `gcd`/`lcm`, heaps (`heap_push`/`heap_pop`)
- `dictionary`: hash maps with fixed-size keys, including string slices
- `regex`: regular expressions
- `math`: libm functions

See `stdlib.md` in the Goose docs for the full reference.
