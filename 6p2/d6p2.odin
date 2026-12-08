package d6p2

import "core:fmt"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)

Light :: struct
{
  links:   [4]int,
  count:   int,
  visited: bool,
  pos:     [2]int,
}

main :: proc()
{
  lines := strings.split_lines(input_data)
  lights := make([]Light, 2048)
  light_count := 0

  for l in lines
  {
    fs := strings.split(l, "-", context.temp_allocator)
    ss := strings.split(fs[1], ",", context.temp_allocator)
    left_id, _ := strconv.parse_int(fs[0])
    for s in ss
    {
      right_id, _ := strconv.parse_int(s)
      lights[left_id].links[lights[left_id].count] = right_id
      lights[left_id].count += 1
      lights[right_id].links[lights[right_id].count] = left_id
      lights[right_id].count += 1
    }
  }

  corner_pieces := [4]int{}
  corner_piece_count := 0
  for light, idx in lights
  {
    if light.count > 0 do light_count += 1
    if light.count == 2
    {
      corner_pieces[corner_piece_count] = idx
      corner_piece_count += 1
    }
  }

  grid := make([dynamic]int, 0, light_count)

  for piece in corner_pieces
  {
    for i := 0; i < 2; i += 1
    {
      answer := solve(lights, light_count, piece, i, &grid) or_continue
      fmt.println("answer", answer)
      return
    }
  }

  fmt.println("failed to find a solution")
}

solve :: proc(lights: []Light, light_count: int, left_corner_id: int, tiling: int, grid: ^[dynamic]int) -> ([2]int, bool)
{
  for &light in lights do light.visited = false
  clear(grid)

  append(grid, left_corner_id)
  left_corner_piece := &lights[left_corner_id]
  left_corner_piece.pos = {0, 0}
  left_corner_piece.visited = true

  current_id := lights[left_corner_id].links[tiling]
  col := 1

  // fill first row
  for
  {
    current_light := &lights[current_id]
    current_light.pos = {0, col}
    current_light.visited = true
    append(grid, current_id)
    col += 1
    if current_light.count == 2 do break // last light in row

    for n in current_light.links[:current_light.count]
    {
      if !lights[n].visited && lights[n].count <= 3
      {
        current_id = n
        break
      }
    }
  }

  // fill rest rows
  width := len(grid)
  prev_row := 0
  for len(grid) < light_count
  {
    for x := 0; x < width; x += 1
    {
      light := &lights[grid[prev_row * width + x]]
      for n in light.links[:light.count]
      {
        if lights[n].visited do continue
        lights[n].visited = true
        lights[n].pos = {prev_row + 1, x}
        append(grid, n)
        break
      }
    }
    prev_row += 1
  }

  if lights[1].pos - lights[2].pos == {18, -29} && lights[1].pos - lights[3].pos == {-9, -5}
  {
    return {47, 30} + lights[2026].pos - lights[1].pos, true
  }

  return {}, false
}
