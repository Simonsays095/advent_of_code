#+feature global-context
package main

import "core:unicode/utf8"
import "core:fmt"
import "core:strings"
import "utils"

@(init)
@(private="file")
register :: proc() {
    register_funcs(2, part1, part2)
}

@(private="file")
part1: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    program := utils.read(inputFile)
    defer delete(program)

    pattern: string : "roygbv"

    pos: int = 0
    for char in program {
        to := strings.index_rune(pattern, char)
        local_to := to % len(pattern)
        local_pos := pos % len(pattern)
        if local_to > local_pos {
            pos += local_to - local_pos
        } else {
            pos += local_to + len(pattern) - local_pos
        }
    }
    if verbose {
        fmt.println(program, pos)
    }
}

remove_first_of :: proc(s: string, r: rune) -> string {
    idx := strings.index_rune(s, r)
    width := utf8.rune_size(r)
    return strings.concatenate({s[:idx], s[idx+width:]})
}

@(private="file")
part2: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    program := utils.read(inputFile)
    defer delete(program)

    pattern: string = "roygbv"
    pos: int = 0
    pos_val: rune = 'r'
    for len(program) > 0 {
        check := pos_val
        for !strings.contains_rune(program, check) {
            if verbose {fmt.println("check:", check, program)}
            local_at := strings.index_rune(pattern, check)
            check = utf8.rune_at_pos(pattern, (local_at - 1) %% len(pattern))
        }

        to := strings.index_rune(pattern, check)
        local_to := to % len(pattern)
        local_pos := pos % len(pattern)
        if local_to > local_pos {
            pos += local_to - local_pos
        } else {
            pos += local_to + len(pattern) - local_pos
        }
        if verbose {fmt.println("good:", check, program, "->", pos)}
        new_program := remove_first_of(program, check)
        delete(program)
        program = new_program
    }
    if verbose {
        fmt.println(pos)
    }
}
