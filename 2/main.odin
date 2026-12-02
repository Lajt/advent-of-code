package main

import "core:unicode/utf8"
import "core:fmt"
import "core:strings"

input_data := #load("input.txt", string)

main :: proc()
{
  robot_program := strings.trim_space(input_data)

  fmt.println("distance", calc_distance(robot_program))

  rearranged_str := rearrange(robot_program)
  fmt.println(rearranged_str)
  fmt.println("rearranged distance", calc_distance(rearranged_str))
}

calc_distance :: proc(robot_program: string) -> int
{
  road     := "roygbv"
  cursor   := 0
  distance := 0

  for step in robot_program
  {
    idx := strings.index_rune(road, step)

    if      cursor == idx do distance += len(road)
    else if cursor  > idx do distance += idx - cursor + len(road)
    else                  do distance += idx - cursor

    cursor = idx
  }

  return distance
}

rearrange :: proc(robot_program: string, allocator := context.allocator) -> string
{
  power := "rvbgyo"
  sb    := strings.builder_make_len_cap(0, len(robot_program), allocator)

  for p in power
  {
    str_data, size := utf8.encode_rune(p)
    str            := string(str_data[:size])
    count          := strings.count(robot_program, str)

    for _ in 0 ..< count do strings.write_string(&sb, str)
  }

  return strings.to_string(sb)
}