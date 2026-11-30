package utils

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

read :: proc(filepath: string) -> (contents: string) {
    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        fmt.println("Error opening file:", filepath)
        return
    }

    contents = string(data[:])
    return
}

read_by_lines :: proc(filepath: string) -> (ret: [dynamic]string) {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
        fmt.println("Error opening file:", filepath)
		return
	}

	it := string(data)
    lines := strings.split_lines(it)
    append(&ret, ..lines)
    return
}

benchmark :: proc(f: proc(string, bool), fileName: string, iters: int) {
    elapsed: time.Duration
    for idx in 0..<iters {
        start := time.tick_now()
        f(fileName, false)
        elapsed += time.tick_since(start)
    }
    msg := fmt.tprintf("%d iterations: avg %.2f us", iters, time.duration_microseconds(elapsed) / f64(iters))
    fmt.println(msg)
}