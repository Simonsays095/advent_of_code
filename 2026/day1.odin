#+feature global-context
package main

import "core:fmt"
import "core:strconv"
import "core:slice"

import "utils"

@(init)
@(private="file")
register :: proc() {
    register_funcs(1, part1, part2)
}

@(private="file")
part1: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    lines := utils.read_by_lines(inputFile)
    defer delete(lines)

    vals: map[string]int = {}
    for line in lines {
        if line not_in vals {
            vals[line] = 0
        }
        vals[line] += 1
    }

    PairEntry :: struct { key: string, val: int}
    pairs := make([dynamic]PairEntry, 0, len(vals))
    for val, count in vals {
        append(&pairs, PairEntry{val, count})
    }
    if verbose {
        fmt.println(pairs)
    }

    slice.sort_by(pairs[:], proc(lhs, rhs: PairEntry) -> bool {
        return lhs.val > rhs.val
    })
    // Take first 3
    prod: int = 1
    for i in 0..<3 {
        valInt, _ := strconv.parse_int(pairs[i].key)
        prod *= valInt
    }
    if verbose {
        fmt.println(pairs, prod)
    }
}

@(private="file")
part2: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    lines := utils.read_by_lines(inputFile)
    defer delete(lines)

    vals: map[string]int = {}
    defer delete(vals)
    for line in lines {
        if line not_in vals {
            vals[line] = 0
        }
        vals[line] += 1
    }

    PairEntry :: struct { key: string, val: int}
    pairs := make([dynamic]PairEntry, 0, len(vals))
    defer delete(pairs)
    for val, count in vals {
        append(&pairs, PairEntry{val, count})
    }
    if verbose {
        fmt.println(pairs)
    }

    slice.sort_by(pairs[:], proc(lhs, rhs: PairEntry) -> bool {
        return lhs.val < rhs.val
    })
    // Take first 3
    prod: int = 1
    for i in 0..<3 {
        valInt, _ := strconv.parse_int(pairs[i].key)
        prod *= valInt
    }
    if verbose {
        fmt.println(pairs, prod)
    }
}
