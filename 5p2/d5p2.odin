package d5p2

import "core:fmt"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)
unique_numbers: map[int]struct{} = {}
sum := 0

main :: proc()
{
  loaded_ops := strings.split(input_data, " ")

  unique_numbers[0] = {}
  visit(loaded_ops, 0)

  fmt.println("total", sum)
}

visit :: proc(ops: []string, current: int)
{
  for op in ops
  {
    next := resolve(op, current)
    if next < 0 do continue
    if next in unique_numbers do continue

    unique_numbers[next] = {}
    sum += next
    visit(ops, next)
  }
}

resolve :: proc(op: string, current: int) -> int
{
  current := current

       if op == "[oct]"  do current = dec_to_oct(current)
  else if op == "[bksp]" do current = bksp(current)
  else if len(op) == 3   do current = add(current, op[1])
  else if op[1] == '*'   do current = mul(current, op[2])
  else if op[1] == '/'   do current = div(current, op[2])
  else if op[3] == '>'   do current = replace(current, op[1], op[4])

  return current >= 10_000 ? -1 : current
}

mul :: proc(dec: int, num: u8) -> int
{
  n := int(num - '0')
  return dec * n
}

div :: proc(dec: int, num: u8) -> int
{
  n := int(num - '0')
  return dec / n
}

add :: proc(dec: int, num: u8) -> int
{
  if dec == 0 do return int(num - '0')

  buf: [256]u8
  str := fmt.bprint(buf[:], dec)
  buf[len(str)] = num
  new_str := string(buf[:len(str) + 1])

  out, ok := strconv.parse_int(new_str); assert(ok)
  return out
}

replace :: proc(dec: int, search, replace: u8) -> int
{
  buf: [256]u8
  str := fmt.bprint(buf[:], dec)

  for &b in buf[:len(str)]
  {
    if b == search do b = replace
  }

  out, ok := strconv.parse_int(str); assert(ok)
  return out
}

bksp :: proc(dec: int) -> int
{
  return dec <= 0 ? 0 : dec / 10
}

dec_to_oct :: proc(dec: int) -> int
{
  out := 0
  dec := dec
  pos := 1

  for dec != 0
  {
    rem := dec % 8
    out += rem * pos
    dec /= 8
    pos *= 10
  }

  return out
}
