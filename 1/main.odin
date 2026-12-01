package main

import "core:fmt"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)

main :: proc()
{
	lines := strings.split_lines(input_data)
	m := make(map[int]int, len(lines))
	for line in lines
	{
		num, ok := strconv.parse_int(line)
		if !ok do continue
		m[num] += 1
	}

	finito: [3][2]int

	for key, val in m
	{
		pushed_down: [2]int = -1
		seen_key := -1
		for &f in finito
		{
			if val > f.y && key != seen_key
			{
				pushed_down = f
				f = {key, val}
				seen_key = f.x
				continue
			}
			if pushed_down.x != -1 && pushed_down.y > f.y
			{
				pushed_down, f = f, pushed_down
			}
		}
	}

	final_answer := finito[0].x * finito[1].x * finito[2].x
	fmt.println("answer:", final_answer)
}
