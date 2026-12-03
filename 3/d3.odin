package d3

import "core:fmt"
import "core:strings"

input_data := #load("input.txt", string)

Grid :: struct
{
  data:   []bool,
  height: int,
  width:  int,
  trees:  [dynamic][2]int,
}

main :: proc()
{
  lines := strings.split_lines(input_data)

  grid := load_tiles(lines)
  fmt.printfln("loaded %dx%d grid with %d trees", grid.width, grid.height, len(grid.trees))

  square_count := 0
  for tree, tree_idx in grid.trees
  {
    for close_tree in grid.trees[tree_idx + 1:]
    {
      if close_tree.y != tree.y do break

      distance := close_tree.x - tree.x
      v3 := [2]int{tree.x, tree.y + distance}
      v4 := [2]int{close_tree.x, close_tree.y + distance}

      if check_grid(grid, v3) && check_grid(grid, v4)
      {
        square_count += 1
      }
    }
  }

  fmt.printfln("found %d squares", square_count)
}

check_grid :: proc(grid: Grid, pos: [2]int) -> bool
{
  if pos.y >= grid.height do return false

  return grid.data[pos.x + pos.y * grid.width]
}

load_tiles :: proc(lines: []string, allocator := context.allocator) -> Grid
{
  height := len(lines)
  width := len(lines[0])

  data := make([]bool, height * width, allocator)
  trees := make([dynamic][2]int, allocator)

  for line, y in lines
  {
    for tile, x in line
    {
      if tile == '#'
      {
        data[x + y * width] = true
        append(&trees, {x, y})
      }
    }
  }

  return Grid{data, height, width, trees}
}
