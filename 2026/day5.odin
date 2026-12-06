#+feature global-context
package main

import "core:strconv"
import "core:text/regex"
import "core:strings"
import "core:math"
import "core:fmt"
import "utils"

@(init)
@(private="file")
register :: proc() {
    register_funcs(5, part1, part2)
}

append_A :: proc(x, A, B: int) -> int {
    return 10*x + A
}

mul_A :: proc(x, A, B: int) -> int {
    return A * x
}

div_A :: proc(x, A, B: int) -> int {
    return x / A
}

octal :: proc(x, A, B: int) -> int {
    res := 0
    for k : uint = 0; 0 < x >> (3*k); k += 1 {
        res += (int(x >> (3*k)) % 8) * int(math.pow10(f32(k)))
    }
    return res
}

strrep_AB :: proc(x, A, B: int) -> int {
    if x == 0 {
        return B if x == A else x
    }
    res := 0
    for div: int = 1; div <= x; div *= 10 {
        digit := (x / div) % 10
        res += (B if digit == A else digit) * div
    }
    return res
}

bksp :: proc(x, A, B: int) -> int {
    return x / 10
}

opcode :: enum{append, mul, div, octal, strrep, bksp}
op_func := [opcode]proc(int,int,int)-> int {
    .append = append_A,
    .mul = mul_A,
    .div = div_A,
    .octal = octal,
    .strrep = strrep_AB,
    .bksp = bksp
}

// [A]: append A = 10*x+A
// [*A]: mult A = A*x
// [/A]: div A = x / A
// [A->B]: see above
// [oct]: see above
// [bksp]: = x/10
@(private="file")
part1: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    append_pattern, _ := regex.create(`\[(\d)\]`)
    defer regex.destroy_regex(append_pattern)
    mul_pattern, _ := regex.create(`\[\*(\d)\]`)
    defer regex.destroy_regex(mul_pattern)
    div_pattern, _ := regex.create(`\[/(\d)\]`)
    defer regex.destroy_regex(div_pattern)
    oct_pattern, _ := regex.create(`\[oct\]`)
    defer regex.destroy_regex(oct_pattern)
    strrep_pattern, _ := regex.create(`\[(\d)->(\d)\]`)
    defer regex.destroy_regex(strrep_pattern)
    bksp_pattern, _ := regex.create(`\[bksp\]`)
    defer regex.destroy_regex(bksp_pattern)

    data := utils.read(inputFile)
    defer delete(data)

    if verbose {fmt.println(strrep_AB(8, 5, 7), strrep_AB(0, 0, 3), strrep_AB(65, 5, 7), strrep_AB(100, 5, 7))}
    if verbose {fmt.println(octal(8, 0, 0), octal(9, 0, 0), octal(65, 0, 0), octal(100, 0, 0))}


    // parse buttons
    button :: struct {op: opcode, A, B: int}
    buttons := make([dynamic]button)
    defer delete(buttons)
    split := strings.split(data, " ")
    defer delete(split)
    if verbose {fmt.println(split)}
    for button_str in split {
        append_match, is_append := regex.match(append_pattern, button_str)
        defer regex.destroy_capture(append_match)
        mul_match, is_mul := regex.match(mul_pattern, button_str)
        defer regex.destroy_capture(mul_match)
        div_match, is_div := regex.match(div_pattern, button_str)
        defer regex.destroy_capture(div_match)
        oct_match, is_oct := regex.match(oct_pattern, button_str)
        defer regex.destroy_capture(oct_match)
        strrep_match, is_strrep := regex.match(strrep_pattern, button_str)
        defer regex.destroy_capture(strrep_match)
        bksp_match, is_bksp := regex.match(bksp_pattern, button_str)
        defer regex.destroy_capture(bksp_match)

        switch {
            case is_append: {
                A, _ := strconv.parse_int(append_match.groups[1])
                append(&buttons, button{.append, A, 0})
            }
            case is_mul: {
                A, _ := strconv.parse_int(mul_match.groups[1])
                append(&buttons, button{.mul, A, 0})
            }
            case is_div: {
                A, _ := strconv.parse_int(div_match.groups[1])
                append(&buttons, button{.div, A, 0})
            }
            case is_oct: {
                append(&buttons, button{.octal, 0, 0})
            }
            case is_strrep: {
                A, _ := strconv.parse_int(strrep_match.groups[1])
                B, _ := strconv.parse_int(strrep_match.groups[2])
                append(&buttons, button{.strrep, A, B})
            }
            case is_bksp: {
                append(&buttons, button{.bksp, 0, 0})
            }
        }
    }
    if verbose {fmt.println(buttons)}

    // Largest possible value: each button appends 9, so 1 -> 9 -> 99 -> 999 etc
    possible :: map[int]struct{}

    found := make(possible)
    found[0] = {}
    defer delete(found)
    for i: int = 0; i < 3; i += 1 {
        if verbose {fmt.println("parsing set:", found)}
        new_found := possible{}
        for num in found {
            for button in buttons {
                new_found[op_func[button.op](num, button.A, button.B)] = {}
            }
        }
        if verbose {fmt.println(new_found)}
        delete(found)
        found = new_found
    }

    sum: int = 0
    for num in found {
        sum += num
    }
    if verbose {fmt.println(sum)}
}

@(private="file")
part2: Solution_Func: proc(inputFile: string, verbose: bool = true) {    append_pattern, _ := regex.create(`\[(\d)\]`)
    defer regex.destroy_regex(append_pattern)
    mul_pattern, _ := regex.create(`\[\*(\d)\]`)
    defer regex.destroy_regex(mul_pattern)
    div_pattern, _ := regex.create(`\[/(\d)\]`)
    defer regex.destroy_regex(div_pattern)
    oct_pattern, _ := regex.create(`\[oct\]`)
    defer regex.destroy_regex(oct_pattern)
    strrep_pattern, _ := regex.create(`\[(\d)->(\d)\]`)
    defer regex.destroy_regex(strrep_pattern)
    bksp_pattern, _ := regex.create(`\[bksp\]`)
    defer regex.destroy_regex(bksp_pattern)

    data := utils.read(inputFile)
    defer delete(data)

    if verbose {fmt.println(strrep_AB(8, 5, 7), strrep_AB(0, 0, 3), strrep_AB(65, 5, 7), strrep_AB(100, 5, 7))}
    if verbose {fmt.println(octal(8, 0, 0), octal(9, 0, 0), octal(65, 0, 0), octal(100, 0, 0))}


    // parse buttons
    button :: struct {op: opcode, A, B: int}
    buttons := make([dynamic]button)
    defer delete(buttons)
    split := strings.split(data, " ")
    defer delete(split)
    if verbose {fmt.println(split)}
    for button_str in split {
        append_match, is_append := regex.match(append_pattern, button_str)
        defer regex.destroy_capture(append_match)
        mul_match, is_mul := regex.match(mul_pattern, button_str)
        defer regex.destroy_capture(mul_match)
        div_match, is_div := regex.match(div_pattern, button_str)
        defer regex.destroy_capture(div_match)
        oct_match, is_oct := regex.match(oct_pattern, button_str)
        defer regex.destroy_capture(oct_match)
        strrep_match, is_strrep := regex.match(strrep_pattern, button_str)
        defer regex.destroy_capture(strrep_match)
        bksp_match, is_bksp := regex.match(bksp_pattern, button_str)
        defer regex.destroy_capture(bksp_match)

        switch {
            case is_append: {
                A, _ := strconv.parse_int(append_match.groups[1])
                append(&buttons, button{.append, A, 0})
            }
            case is_mul: {
                A, _ := strconv.parse_int(mul_match.groups[1])
                append(&buttons, button{.mul, A, 0})
            }
            case is_div: {
                A, _ := strconv.parse_int(div_match.groups[1])
                append(&buttons, button{.div, A, 0})
            }
            case is_oct: {
                append(&buttons, button{.octal, 0, 0})
            }
            case is_strrep: {
                A, _ := strconv.parse_int(strrep_match.groups[1])
                B, _ := strconv.parse_int(strrep_match.groups[2])
                append(&buttons, button{.strrep, A, B})
            }
            case is_bksp: {
                append(&buttons, button{.bksp, 0, 0})
            }
        }
    }
    if verbose {fmt.println(buttons)}

    // Largest possible value: each button appends 9, so 1 -> 9 -> 99 -> 999 etc
    possible :: map[int]struct{}

    found := make(possible)
    found[0] = {}
    defer delete(found)
    changed: bool = true
    for changed {
        if verbose {fmt.println("parsing set:", found)}
        new_found := possible{}
        changed = false
        for num in found {
            for button in buttons {
                next := op_func[button.op](num, button.A, button.B)
                if next >= 10000 {continue}
                if next not_in found {changed = true}
                new_found[next] = {}
                // new_found[op_func[button.op](num, button.A, button.B)] = {}
            }
        }
        // if verbose {fmt.println(new_found)}
        delete(found)
        found = new_found
    }

    sum: int = 0
    for num in found {
        sum += num
    }
    if verbose {fmt.println(sum)}
}
