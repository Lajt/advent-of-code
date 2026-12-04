package d4

import "core:fmt"
import "core:strings"

input_data := #load("input.txt", string)

main :: proc()
{
  lines := strings.split_lines(strings.trim_right_space(input_data))

  total := process(lines)
  fmt.println("total:", total)

  giant_line := strings.concatenate(lines)
  giant_line_res := process({giant_line})
  fmt.println("giant:", giant_line_res)
}

process :: proc(data: []string) -> int
{
  total := 0

  for str in data
  {
    for stride := 1; stride <= len(str); stride += 1
    {
      if align(str, stride)
      {
        total += stride
        break
      }
    }
  }

  return total
}

align :: proc(str: string, stride: int) -> bool
{
  verifier := make([]rune, stride)
  defer delete(verifier)

  for char, idx in str
  {
    if char == '?' do continue

    verifier_idx := idx % stride

    if verifier[verifier_idx] == 0
    {
      verifier[verifier_idx] = char
    }
    else if verifier[verifier_idx] != char
    {
      return false
    }
  }

  return true
}
