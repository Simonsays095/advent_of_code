#+feature global-context
package main

import "core:strings"
import "core:slice"
import "core:fmt"
import "utils"

@(init)
@(private="file")
register :: proc() {
    register_funcs(4, part1, part2)
}

Chars :: bit_set['a'..='z']
All_Instructions: Chars = {'r', 'o', 'y', 'g', 'b', 'v'}

get_string :: proc(insts: []Chars, allocator := context.allocator) -> string {
    b := strings.builder_make(allocator)

    for inst in insts {
        for elem in inst {
            // Get the first element
            strings.write_rune(&b, elem)
            break
        }
    }
    return strings.to_string(b)
}

get_instructions :: proc(barcode: string, verbose: bool, allocator := context.allocator) -> (string, bool) {
    if verbose {fmt.println(barcode)}
    found_inst: bool = false
    for inst_len in 1..=len(barcode) {
        possibilities := make([dynamic]Chars, inst_len)
        defer delete(possibilities)
        slice.fill(possibilities[:], All_Instructions)
        ok: bool = true
        for x, idx in barcode {
            if x == '?' {
                continue
            }
            inst_idx := idx % inst_len
            found := x in possibilities[inst_idx]
            if !found {
                ok = false
                break
            }
            // Only x is possible at this instruction
            possibilities[inst_idx] = {x}
        }
        if ok {
            if verbose {fmt.println("Valid:", inst_len, possibilities[:])}
            found_inst = true
            return get_string(possibilities[:], allocator), true
        }
    }
    return "", false
}

@(private="file")
part1: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    lines := utils.read_by_lines(inputFile)
    defer delete(lines)
    defer for &line in lines {
        delete(line)
    }

    count: int = 0
    for barcode in lines {
        instructions, allocated := get_instructions(barcode, verbose)
        defer if allocated {delete(instructions)}
        if verbose {fmt.println(instructions)}
        count += len(instructions)
    }
    if verbose {fmt.println(count)}
}

@(private="file")
part2: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    data := utils.read(inputFile)
    if verbose {fmt.println(data)}
    defer delete(data)

    barcode, did_allocate := strings.remove_all(data, "\r\n")
    defer if did_allocate {delete(barcode)}
    if verbose {fmt.println("combined:", barcode)}

    instructions, allocated := get_instructions(barcode, verbose)
    defer if allocated {delete(instructions)}
    if verbose {fmt.println(instructions, len(instructions))}
}
