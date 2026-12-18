// Casos de prueba de la especificación 08_Efficient_Sort.md (11 filas).
//
// Adaptación: V representa la entrada ausente con `?[]int` y `none`, distinta
// de `[]`. Los helpers `heap_build`, `sift_down`, `rb_*` son la superficie de
// inspección (Vía B); las invariantes del árbol y del heap se comprueban aquí.

import efficient_sort.src as es

struct SortCase {
	name     string
	inputs   [][]int
	expected [][]int
}

const sort_cases = [
	SortCase{'unordered sequence', [[12, 11, 13, 5, 6, 7]], [[5, 6, 7, 11, 12, 13]]},
	SortCase{'sequence with duplicates', [[4, 10, 3, 5, 1, 4]], [[1, 3, 4, 4, 5, 10]]},
	SortCase{'all equal', [[5, 5, 5]], [[5, 5, 5]]},
	SortCase{'ascending', [[1, 2, 3, 4, 5]], [[1, 2, 3, 4, 5]]},
	SortCase{'reverse-ordered sequence', [[9, 8, 7, 6, 5, 4]], [[4, 5, 6, 7, 8, 9]]},
	SortCase{'odd and even sized sequences', [[3, 1, 2], [4, 2, 1, 3]], [[1, 2, 3], [1, 2, 3, 4]]},
	SortCase{'sequence with negatives', [[0, -5, 7, -2, 3]], [[-5, -2, 0, 3, 7]]},
	SortCase{'two elements', [[2, 1], [1, 2], [1, 1]], [[1, 2], [1, 2], [1, 1]]},
	SortCase{'repeated negatives', [[-1, 0, -1]], [[-1, -1, 0]]},
	SortCase{'single element and empty', [[1], []], [[1], []]},
]

fn quick_variant(mut arr []int) ?[]int {
	mut input := ?[]int(arr)
	return es.quick_sort(mut input)
}

fn heap_variant(mut arr []int) ?[]int {
	mut input := ?[]int(arr)
	return es.heap_sort(mut input)
}

fn merge_variant(mut arr []int) ?[]int {
	return es.merge_sort(?[]int(arr))
}

fn rb_variant(mut arr []int) ?[]int {
	return es.red_black_tree_sort(?[]int(arr))
}

fn assert_sort_cases(subject string, sort_fn fn (mut []int) ?[]int, in_place bool) {
	for c in sort_cases {
		for i, fixture in c.inputs {
			mut input := fixture.clone()
			label := '${subject} (${c.name} #${i})'
			result := sort_fn(mut input) or {
				assert false, '${label} should return a sequence'
				return
			}
			assert result == c.expected[i], '${label} should return the sorted sequence'
			assert result.len == fixture.len, '${label} should preserve the length'
			if in_place {
				assert input == c.expected[i], '${label} should leave the input sorted in place'
				if input.len > 0 {
					assert voidptr(result.data) == voidptr(input.data), '${label} should retain the input identity'
				}
			} else {
				assert input == fixture, '${label} should not alter its input'
				if input.len > 0 {
					assert voidptr(result.data) != voidptr(input.data), '${label} should return a different container'
				}
			}
		}
	}
}

fn test_quick_sort_cases() {
	assert_sort_cases('quick_sort', quick_variant, true)
}

fn test_merge_sort_cases() {
	assert_sort_cases('merge_sort', merge_variant, false)
}

fn test_heap_sort_cases() {
	assert_sort_cases('heap_sort', heap_variant, true)
}

fn test_red_black_tree_sort_cases() {
	assert_sort_cases('red_black_tree_sort', rb_variant, false)
}

fn test_absent_input_is_distinct_from_empty() {
	mut absent := ?[]int(none)
	assert es.quick_sort(mut absent) == none, 'quick_sort should return absent for absent input'
	absent = none
	assert es.heap_sort(mut absent) == none, 'heap_sort should return absent for absent input'
	assert es.merge_sort(none) == none, 'merge_sort should return absent for absent input'
	assert es.red_black_tree_sort(none) == none, 'red_black_tree_sort should return absent for absent input'

	for fixture in [[]int{}, [0], [-1]] {
		mut quick_input := ?[]int(fixture.clone())
		quick := es.quick_sort(mut quick_input) or {
			assert false, 'quick_sort should return present for ${fixture}'
			return
		}
		assert quick == fixture, 'quick_sort should return ${fixture} as present'
		mut heap_input := ?[]int(fixture.clone())
		heap := es.heap_sort(mut heap_input) or {
			assert false, 'heap_sort should return present for ${fixture}'
			return
		}
		assert heap == fixture, 'heap_sort should return ${fixture} as present'
		merged := es.merge_sort(?[]int(fixture)) or {
			assert false, 'merge_sort should return present for ${fixture}'
			return
		}
		assert merged == fixture, 'merge_sort should return ${fixture} as present'
		tree := es.red_black_tree_sort(?[]int(fixture)) or {
			assert false, 'red_black_tree_sort should return present for ${fixture}'
			return
		}
		assert tree == fixture, 'red_black_tree_sort should return ${fixture} as present'
	}
}

// Heap: propiedad padre >= hijos, prefijo <= sufijo y sufijo ordenado.
fn assert_heap_property(arr []int, active int, label string) {
	for i in 0 .. active {
		left := 2 * i + 1
		right := 2 * i + 2
		if left < active {
			assert arr[i] >= arr[left], '${label} should keep parent >= left child at ${i}'
		}
		if right < active {
			assert arr[i] >= arr[right], '${label} should keep parent >= right child at ${i}'
		}
	}
}

fn assert_heap_partition(arr []int, active int, label string) {
	for i in active .. arr.len {
		if i + 1 < arr.len {
			assert arr[i] <= arr[i + 1], '${label} should keep the suffix sorted'
		}
		for j in 0 .. active {
			assert arr[j] <= arr[i], '${label} should keep prefix <= suffix'
		}
	}
}

fn assert_heap_steps(fixture []int) {
	label := 'heap ${fixture}'
	mut arr := fixture.clone()
	built := es.heap_build(mut arr) or {
		assert false, '${label} should build'
		return
	}
	assert built.len == fixture.len, '${label} should preserve length after build'
	assert_heap_property(arr, arr.len, '${label} after build')
	mut active := arr.len
	for active > 1 {
		arr[0], arr[active - 1] = arr[active - 1], arr[0]
		active--
		es.sift_down(mut arr, active, 0) or {
			assert false, '${label} should sift down at active ${active}'
			return
		}
		assert_heap_property(arr, active, '${label} after extraction to ${active}')
		assert_heap_partition(arr, active, '${label} after extraction to ${active}')
	}
	mut expected := fixture.clone()
	expected.sort()
	assert arr == expected, '${label} should end sorted'
}

fn test_heap_invariants_odd_and_even_sizes() {
	assert_heap_steps([12, 11, 13, 5, 6, 7])
	assert_heap_steps([3, 1, 2])
	assert_heap_steps([4, 2, 1, 3])
	assert_heap_steps([9, 8, 7, 6, 5])
	assert_heap_steps([4, 10, 3, 5, 1, 4])
}

// Árbol rojo-negro (LLRB): invariantes verificadas desde las pruebas.
struct Check {
	height int
	count  int
}

fn check_node(node ?&es.Node, lo ?int, hi ?int, label string) Check {
	n := node or { return Check{1, 0} }
	key := es.rb_key(n)
	if l := lo {
		assert key > l, '${label} should keep BST order against ancestor lower bound'
	}
	if h := hi {
		assert key < h, '${label} should keep BST order against ancestor upper bound'
	}
	assert es.rb_count(n) > 0, '${label} should keep positive counts'
	red := es.rb_is_red(n)
	if right := es.rb_right(n) {
		assert !es.rb_is_red(right), '${label} should have no red right links'
	}
	if red {
		if left := es.rb_left(n) {
			assert !es.rb_is_red(left), '${label} should have no red-red links'
		}
	}
	l := check_node(es.rb_left(n), lo, key, label)
	r := check_node(es.rb_right(n), key, hi, label)
	assert l.height == r.height, '${label} should have equal black height'
	return Check{
		height: l.height + if red { 0 } else { 1 }
		count: l.count + r.count + es.rb_count(n)
	}
}

fn assert_tree_scenario(values []int) {
	mut tree := es.rb_empty()
	mut inserted := 0
	for v in values {
		es.rb_insert(mut tree, v)
		inserted++
		label := 'red-black tree ${values} after inserting ${v}'
		root := es.rb_root(tree) or {
			assert false, '${label} should have a root'
			return
		}
		assert !es.rb_is_red(root), '${label} should have a black root'
		c := check_node(root, none, none, label)
		assert c.count == inserted, '${label} should have counts summing to the insertions'
	}
	mut expected := values.clone()
	expected.sort()
	assert es.rb_to_sequence(tree) == expected, 'red-black tree ${values} should emit the in-order sequence'
}

fn test_red_black_tree_invariants() {
	assert_tree_scenario([1, 2])
	assert_tree_scenario([3, 2, 1])
	assert_tree_scenario([3, 1, 2])
	assert_tree_scenario([1, 2, 3, 4, 5, 6, 7])
	assert_tree_scenario([7, 6, 5, 4, 3, 2, 1])
	assert_tree_scenario([2, 2, 1, 3, 2])
}

fn test_red_black_empty_tree() {
	tree := es.rb_empty()
	assert es.rb_root(tree) == none, 'empty red-black tree should have no root'
	assert es.rb_to_sequence(tree) == []int{}, 'empty red-black tree should emit an empty sequence'
}
