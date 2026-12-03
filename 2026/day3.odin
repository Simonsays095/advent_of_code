#+feature global-context
package main

import "core:unicode/utf8"
import "core:fmt"
import "utils"

@(init)
@(private="file")
register :: proc() {
    register_funcs(3, part1, part2)
}

@(private="file")
part1: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    lines := utils.read_by_lines(inputFile)
    defer delete(lines)
    defer for &line in lines {
        delete(line)
    }

    N := len(lines)
    grid := make([dynamic][dynamic]bool, N)
    defer delete(grid)
    defer for &row in grid {
        delete(row)
    }
    for i in 0..<N {
        grid[i] = make([dynamic]bool, N)
        for j in 0..<len(lines[i]) {
            grid[i][j] = (utf8.rune_at(lines[i], j) == '#')
        }
    }

    count: int = 0
    for tlx in 0..<N-1 {
        for tly in 0..<N-1 {
            for size in 1..<min(N-tlx,N-tly) {
                brx := tlx + size
                bry := tly + size
                if grid[tly][tlx] && grid[tly][brx] && grid[bry][tlx] && grid[bry][brx] {
                    count += 1
                }
            }
        }
    }
    if verbose {
        fmt.println(count)
    }
}

@(private="file")
part2: Solution_Func: proc(inputFile: string, verbose: bool = true) {
    lines := utils.read_by_lines(inputFile)
    defer delete(lines)
    defer for &line in lines {
        delete(line)
    }

    N := len(lines)
    grid := make([dynamic][dynamic]bool, N)
    defer delete(grid)
    defer for &row in grid {
        delete(row)
    }

    corners := make([dynamic][2]int)
    defer delete(corners)
    for i in 0..<N {
        grid[i] = make([dynamic]bool, N)
        for j in 0..<len(lines[i]) {
            grid[i][j] = (utf8.rune_at(lines[i], j) == '#')
            if utf8.rune_at(lines[i], j) == '#' {
                append(&corners, {j,i})
            }
        }
    }

    count: int = 0
    // for tl in corners {
    for i in 0..<len(corners)-1 {
        tl := corners[i]
        for j in i+1..<len(corners) {
            br := corners[j]
            diag := br - tl
            // Skip br unless diag is in quadrant 4 (cutting out 3/4 of br points)
            // --> avoids 4-fold symmetry duplicates and overcounting.
            if br.x <= tl.x {
                continue
            }
            u := [2]int{diag.y + diag.x, diag.y - diag.x}
            if u.x % 2 > 0 || u.y % 2 > 0 {
                continue
            }
            tr := tl + u / 2
            bl := br - u / 2
            // Only these bounds need checking due to square orientation
            if bl.y >= N || bl.x < 0 || tr.x >= N || tr.y < 0 {
                continue
            }
            // tl/br already confirmed
            if grid[tr.y][tr.x] && grid[bl.y][bl.x] {
                count += 1
            }
        }
    }
    if verbose {
        fmt.println(count)
    }
}
