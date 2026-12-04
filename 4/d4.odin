package d4

import "core:fmt"
import "core:strings"

input_data := #load("input.txt", string)

color_set :: bit_set['a' ..= 'z']{'r', 'o', 'y', 'g', 'b', 'v'}

main :: proc()
{
  lines := strings.split_lines(strings.trim_right_space(input_data))
  total := 0

  for l in lines
  {
    res := process(l)
    assert(res > 0)
    total += res
  }
  fmt.println("total:", total)

  giant_line := strings.concatenate(lines)
  giant_line_res := process(giant_line, 6666)
  fmt.println("giant:", giant_line_res)
}

process :: proc(str: string, stride_limit := 10) -> int
{
  uniq := count_unique_colors(str)

  if uniq == 0 || uniq == 1 do return 1

  for stride := uniq ; stride < stride_limit; stride += 1
  {
    result := align(str, stride)
    if result > 0 do return result
  }

  return -1
}

align :: proc(str: string, stride: int) -> int
{
  verifier := make([]rune, stride)
  defer delete(verifier)

  for char, idx in str
  {
    verifier_idx := idx % stride
    if verifier[verifier_idx] == 0 && char != '?'
    {
      verifier[verifier_idx] = char
    }
    else if verifier[verifier_idx] != char
    {
      if char == '?' do continue
      return -1
    }
  }

  return stride
}

count_unique_colors :: proc(str: string) -> int
{
  seen: bit_set['a' ..= 'z']
  for char in str
  {
    if char == '?' do continue
    seen += {char}
  }
  return card(seen & color_set)
}
