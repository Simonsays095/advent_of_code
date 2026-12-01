package main

import "utils"

import "core:flags"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

// int -> (part1, part2)
run_funcs := [25][2]proc(string, bool) {
    1 = {day1_part1_impl, day1_part2_impl},
    // @Append newly-created day funcs here
}

new_day :: proc(day_num: int) {
    numStrBuf : [4]byte
    numStr := strconv.write_int(numStrBuf[:], i64(day_num), 10)
    // Update harness.odin with new lines for the new day
    lines := utils.read_by_lines("harness.odin")
    defer delete(lines)
    newLine := strings.concatenate({"    ", numStr, " = {day", numStr, "_part1_impl, day", numStr, "_part2_impl},"})
    for line, idx in lines {
        if line == newLine {
            break // already added
        }
        if strings.contains(line, "// @Append") {
            fmt.println("Appended line at", idx)
            inject_at(&lines, idx, newLine)
            break
        }
    }
    err := os.write_entire_file_from_string("harness.odin", strings.join(lines[:], "\n"))
    if err != nil {
        fmt.println("Error while writing new file")
    }
    // Copy aoc.odin.template to a new file for building into the harness, copying in the day number
    str := utils.read("aoc.odin.template")
    defer delete(str, context.allocator)
    new_str, _ := strings.replace_all(str, "DAY_NUM", numStr)
    err = os.write_entire_file_from_string(strings.concatenate({"day",numStr,".odin"}), new_str)
    if err != nil {
        fmt.println("Error while writing new file")
    }

    // Create empty input files
    err = os.write_entire_file_from_string(strings.concatenate({"day", numStr, "_example.input"}), {})
    err = os.write_entire_file_from_string(strings.concatenate({"day", numStr, ".input"}), {})
}

CMDFlagOptions :: struct {
    day_num: int `args:"pos=0,required"`,
    part: int,
    input: string,
    create: bool
}

main :: proc() {
    // Interpret command-line arguments:
    // ./2026.exe <day_num> [-part <part_num>] [-input <filename>]
    // ./2026.exe <day_num> [-create]
    opt := CMDFlagOptions{
        part=1
    }

    flags.parse_or_exit(&opt, os.args, .Odin)
    assert(!opt.create || (opt.part == 1 && len(opt.input) == 0))
    if !opt.create && len(opt.input) == 0 {
        dayNumStrBuf : [4]byte
        dayNumStr := strconv.write_int(dayNumStrBuf[:], i64(opt.day_num), 10)
        opt.input = strings.concatenate({"day", dayNumStr, "_example.input"})
    }

    if opt.create {
        new_day(opt.day_num)
        return
    }
    
    exec_func := run_funcs[opt.day_num][opt.part-1] // 1 or 2 -> index 0 or 1.
    assert(exec_func != nil)

    // Run once to get the answer (verbose), then benchmark
    fmt.println("Running part", opt.part, "on input", opt.input)
    exec_func(opt.input, true)
    utils.benchmark(exec_func, opt.input, 100)
}