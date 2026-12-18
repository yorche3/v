module src

@[heap]
pub struct Node {
mut:
	key   int
	count int
	color bool
	left  ?&Node
	right ?&Node
}

pub struct RbTree {
mut:
	root ?&Node
}

// Intercambio O(1) sobre el array mutable.
fn swap_items(mut data []int, i int, j int) {
	temp := data[i]
	data[i] = data[j]
	data[j] = temp
}

// --- Quick Sort -------------------------------------------------------------

// Hoare con pivote en el índice central. Recurre solo sobre la partición menor
// e itera la mayor: la pila queda acotada por O(log n).
pub fn quick_sort(mut arr ?[]int) ?[]int {
	if v := arr {
		if v.len > 1 {
			quick_sort_range(mut v, 0, v.len - 1)
		}
		return v
	}
	return none
}

fn quick_sort_range(mut data []int, low int, high int) {
	mut lo := low
	mut hi := high
	for lo < hi {
		p := partition(mut data, lo, hi)
		if p - lo < hi - p - 1 {
			quick_sort_range(mut data, lo, p)
			lo = p + 1
		} else {
			quick_sort_range(mut data, p + 1, hi)
			hi = p
		}
	}
}

// Devuelve una frontera p con low <= p < high (no la posición final del pivote).
fn partition(mut data []int, low int, high int) int {
	pivot := data[low + (high - low) / 2]
	mut i := low
	mut j := high
	for {
		for i < high && data[i] < pivot {
			i++
		}
		for j > low && data[j] > pivot {
			j--
		}
		if i >= j {
			return j
		}
		swap_items(mut data, i, j)
		i++
		j--
	}
	return j
}

// --- Merge Sort -------------------------------------------------------------

pub fn merge_sort(arr ?[]int) ?[]int {
	values := arr or { return none }
	return merge_sort_values(values)
}

fn merge_sort_values(values []int) []int {
	if values.len <= 1 {
		return values.clone()
	}
	mid := values.len / 2
	left := merge_sort_values(values[..mid])
	right := merge_sort_values(values[mid..])
	return merge_lists(left, right)
}

// Fusión manual estable: en caso de empate gana la izquierda.
fn merge_lists(left []int, right []int) []int {
	mut result := []int{cap: left.len + right.len}
	mut i := 0
	mut j := 0
	for i < left.len && j < right.len {
		if left[i] <= right[j] {
			result << left[i]
			i++
		} else {
			result << right[j]
			j++
		}
	}
	for i < left.len {
		result << left[i]
		i++
	}
	for j < right.len {
		result << right[j]
		j++
	}
	return result
}

// --- Heap Sort --------------------------------------------------------------

pub fn heap_sort(mut arr ?[]int) ?[]int {
	if v := arr {
		n := v.len
		if n > 1 {
			heap_build(mut v) or { return none }
			mut last := n - 1
			for last > 0 {
				swap_items(mut v, 0, last)
				sift_down(mut v, last, 0) or { return none }
				last--
			}
		}
		return v
	}
	return none
}

// Construcción bottom-up del max-heap plano: O(n).
pub fn heap_build(mut arr []int) ?[]int {
	n := arr.len
	mut i := n / 2
	for i > 0 {
		i--
		sift_down(mut arr, n, i) or { return none }
	}
	return arr
}

// Restaura el max-heap sobre el prefijo [0, n) descendiendo desde root.
// Precondición: 0 <= root < n <= arr.len; si no se cumple devuelve none sin
// mutar el array.
pub fn sift_down(mut arr []int, n int, root int) ?[]int {
	if n > arr.len || root < 0 || root >= n {
		return none
	}
	half := n / 2
	mut current := root
	for current < half {
		mut largest := current
		left := 2 * current + 1
		right := left + 1
		if arr[left] > arr[largest] {
			largest = left
		}
		if right < n && arr[right] > arr[largest] {
			largest = right
		}
		if largest == current {
			break
		}
		swap_items(mut arr, current, largest)
		current = largest
	}
	return arr
}

// --- Árbol rojo-negro LLRB (2-3) -------------------------------------------

pub fn red_black_tree_sort(arr ?[]int) ?[]int {
	values := arr or { return none }
	mut tree := rb_empty()
	for value in values {
		rb_insert(mut tree, value)
	}
	return rb_to_sequence(tree)
}

pub fn rb_empty() &RbTree {
	return &RbTree{}
}

// Inserción completa: inserta, repara el camino y pinta la raíz de negro.
pub fn rb_insert(mut tree RbTree, value int) {
	root := llrb_insert(tree.root, value) or { return }
	mut node := root
	node.color = false
	tree.root = node
}

fn is_red(node ?&Node) bool {
	if n := node {
		return n.color
	}
	return false
}

fn rotate_left(mut node &Node) &Node {
	mut child := node.right or { return node }
	node.right = child.left
	child.left = node
	child.color = node.color
	node.color = true
	return child
}

fn rotate_right(mut node &Node) &Node {
	mut child := node.left or { return node }
	node.left = child.right
	child.right = node
	child.color = node.color
	node.color = true
	return child
}

fn flip_colors(mut node &Node) {
	node.color = !node.color
	if left := node.left {
		mut l := left
		l.color = !l.color
	}
	if right := node.right {
		mut r := right
		r.color = !r.color
	}
}

// Inserción LLRB 2-3 de referencia, sin enlaces al padre. Devuelve la raíz del
// subárbol, que puede ser roja: ennegrecerla es tarea de rb_insert.
fn llrb_insert(node ?&Node, value int) ?&Node {
	if n := node {
		mut root := n
		if value < root.key {
			root.left = llrb_insert(root.left, value)
		} else if value > root.key {
			root.right = llrb_insert(root.right, value)
		} else {
			root.count++
		}
		if is_red(root.right) && !is_red(root.left) {
			mut current := root
			root = rotate_left(mut current)
		}
		if is_red(root.left) {
			if left := root.left {
				if is_red(left.left) {
					mut current := root
					root = rotate_right(mut current)
				}
			}
		}
		if is_red(root.left) && is_red(root.right) {
			mut current := root
			flip_colors(mut current)
		}
		return root
	}
	return &Node{
		key: value
		count: 1
		color: true
	}
}

// Emisión in-order: O(n), porque `<<` es O(1) amortizado y cada clave se escribe
// count veces.
fn append_in_order(node ?&Node, mut result []int) {
	if n := node {
		append_in_order(n.left, mut result)
		for _ in 0 .. n.count {
			result << n.key
		}
		append_in_order(n.right, mut result)
	}
}

pub fn rb_to_sequence(tree &RbTree) []int {
	mut result := []int{}
	append_in_order(tree.root, mut result)
	return result
}

pub fn rb_root(tree &RbTree) ?&Node {
	return tree.root
}

pub fn rb_key(node &Node) int {
	return node.key
}

pub fn rb_count(node &Node) int {
	return node.count
}

pub fn rb_is_red(node &Node) bool {
	return node.color
}

pub fn rb_left(node &Node) ?&Node {
	return node.left
}

pub fn rb_right(node &Node) ?&Node {
	return node.right
}
