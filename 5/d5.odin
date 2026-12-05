package d5

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)
unique_numbers: map[int]struct{} = {}

main :: proc()
{
  loaded_ops := strings.split(input_data, " ")
  ops := slice.concatenate([][]string{{"no_op"}, loaded_ops})
  max_comb := len(ops) * len(ops) * len(ops)

  for cmb := 0; cmb < max_comb; cmb += 1
  {
    a := cmb / 100
    b := cmb / 10 % 10
    c := cmb % 10
    microwave({ops[a], ops[b], ops[c]})
  }

  sum := 0
  for uniq in unique_numbers do sum += uniq

  fmt.println("total", sum)
}

microwave :: proc(ops: []string)
{
  current := 0

  for op in ops
  {
    if op == "no_op" do continue
    else if op == "[oct]"  do current = dec_to_oct(current)
    else if op == "[bksp]" do current = bksp(current)
    else if len(op) == 3   do current = add(current, op[1])
    else if op[1] == '*'   do current = mul(current, op[2])
    else if op[1] == '/'   do current = div(current, op[2])
    else if op[3] == '>'   do current = replace(current, op[1], op[4])
  }

  unique_numbers[current] = {}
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
