package main

import "utils"

import "core:flags"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

// Self-registry of solutions
Solution_Func :: proc(string, bool)
run_funcs : map[int][2]Solution_Func
register_funcs :: proc(day: int, part1 : Solution_Func, part2 : Solution_Func) {
    run_funcs[day] = {part1, part2}
}

new_day :: proc(day_num: int) {
    numStrBuf : [4]byte
    numStr := strconv.write_int(numStrBuf[:], i64(day_num), 10)

    // Copy aoc.odin.template to a new file for building into the harness, copying in the day number
    str := utils.read("aoc.odin.template")
    defer delete(str, context.allocator)
    new_str, _ := strings.replace_all(str, "DAY_NUM", numStr)
    err := os.write_entire_file_from_string(strings.concatenate({"day",numStr,".odin"}), new_str)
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