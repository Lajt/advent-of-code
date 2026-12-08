package d6

import "core:container/queue"
import "core:fmt"
import "core:strconv"
import "core:strings"

input_data := #load("input.txt", string)

Light :: struct
{
  links:   [4]int,
  count:   int,
  visited: bool,
}

main :: proc()
{
  lines := strings.split_lines(input_data)
  lights := make([]Light, 2048)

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

  q: queue.Queue(int)
  queue.init(&q)

  border_size := 0

  for &light, idx in lights
  {
    if idx > 0 && light.count == 0
    {
      fmt.println("light size=", idx - 1)
      break
    }
    if light.count == 2 || light.count == 3
    {
      light.visited = true
      queue.enqueue(&q, idx)
      border_size += 1
    }
  }

  fmt.println("border size=", border_size)

  last_id := -1

  for
  {
    next_id := queue.pop_front_safe(&q) or_break
    last_id = next_id
    light := &lights[next_id]

    for i := 0; i < light.count; i += 1
    {
      light_id := light.links[i]
      if lights[light_id].visited do continue

      lights[light_id].visited = true
      queue.enqueue(&q, light_id)
    }
  }

  fmt.printfln("last(%d) %v", last_id, lights[last_id])
}
