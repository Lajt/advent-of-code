package d7

import "core:fmt"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)

Operation :: enum
{
  Offset,
  Between,
}

Node :: struct
{
  label:     string,
  pos:       [2]int,
  offset:    [2]int,
  resolved:  bool,
  a_label:   string,
  b_label:   string,
  operation: Operation,
}

main :: proc()
{
  fmt.println("started")
  m: map[string]int
  lines := strings.split_lines(input_data)
  nodes := make([dynamic]Node, 0, len(lines))

  for l, idx in lines
  {
    str := strings.split(l, " is ")
    node := Node \
    {
      label = str[0],
    }
    m[str[0]] = idx

    if strings.contains(l, " is at ")
    {
      // at 10606,13707
      s := strings.trim_prefix(str[1], "at ")
      s1, _, s2 := strings.partition(s, ",")
      n1, _ := strconv.parse_int(s1)
      n2, _ := strconv.parse_int(s2)
      node.pos = {n1, n2}
      node.resolved = true
      append(&nodes, node)
      continue
    }
    else if strings.contains(l, "from")
    {
      // +17,-161 from A
      s1, _, tail := strings.partition(str[1], ",")
      s2, _, label := strings.partition(tail, " from ")

      n1, _ := strconv.parse_int(s1)
      n2, _ := strconv.parse_int(s2)
      node.offset = {n1, n2}
      node.a_label = label
      node.operation = .Offset
      append(&nodes, node)
      continue
    }
    else if strings.contains(l, "between")
    {
      // between F and C
      s := strings.trim_prefix(str[1], "between ")
      s1, _, s2 := strings.partition(s, " and ")
      node.a_label = s1
      node.b_label = s2
      node.operation = .Between
      append(&nodes, node)
      continue
    }
    else
    {
      panic("not supported")
    }
  }

  starting_node := m["SHOVEL"]
  stack: [dynamic]int
  append(&stack, starting_node)

  for len(stack) > 0
  {
    resolved := resolve(stack[len(stack) - 1], nodes[:], m, &stack)
    if resolved do pop_safe(&stack)
  }
  fmt.println(nodes[starting_node].pos)
  fmt.println("finished")
}

resolve :: proc(node_id: int, nodes: []Node, m: map[string]int, stack: ^[dynamic]int) -> bool
{
  node := &nodes[node_id]

  switch node.operation
  {
  case .Offset:
    a_idx := m[node.a_label]
    a := &nodes[a_idx]
    if !a.resolved
    {
      append(stack, a_idx)
      return false
    }
    // a + pos
    node.pos += node.offset + a.pos
    node.resolved = true

  case .Between:
    a_idx := m[node.a_label]
    a := &nodes[a_idx]
    if !a.resolved
    {
      append(stack, a_idx)
      return false
    }
    b_idx := m[node.b_label]
    b := &nodes[b_idx]
    if !b.resolved
    {
      append(stack, b_idx)
      return false
    }

    // a + b / 2
    node.pos = (a.pos + b.pos) / 2
    node.resolved = true
  }

  return true
}
