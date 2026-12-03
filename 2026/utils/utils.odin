package utils

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

read :: proc(filepath: string, allocator := context.allocator) -> (contents: string) {
    data, err := os.read_entire_file(filepath, allocator)
    if err != nil {
        fmt.println("Error opening file:", filepath)
        return
    }

    contents = string(data)
    return
}

read_by_lines :: proc(filepath: string, allocator := context.allocator) -> []string {
	data, err := os.read_entire_file(filepath, allocator)
    defer delete(data)
	if err != nil {
        fmt.println("Error opening file:", filepath)
		return nil
	}

	it := string(data)
    split := strings.split_lines(it, context.temp_allocator)
    ret := make([]string, len(split), allocator)
    for line, i in split {
        ret[i] = strings.clone(line, allocator)
    }
    return ret
}

benchmark :: proc(f: proc(string, bool), fileName: string, iters: int) {
    elapsed: time.Duration
    for idx in 0..<iters {
        start := time.tick_now()
        f(fileName, false)
        elapsed += time.tick_since(start)
        free_all(context.temp_allocator)
    }
    msg := fmt.tprintf("%d iterations: avg %.2f us", iters, time.duration_microseconds(elapsed) / f64(iters))
    fmt.println(msg)
}