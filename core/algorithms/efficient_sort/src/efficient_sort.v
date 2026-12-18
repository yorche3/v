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

// Desempaqueta el opcional en una cabecera de `[]int` (mismos datos, sin
// clonar) para poder ordenar in situ. V 0.5.2 rechaza `mut v := arr or { ... }`
// porque exige clonar el array, y al compilar con `v -shared` tampoco admite
// el smartcast `if v := arr { ... }` sobre un parámetro mutable opcional.
fn unwrap_slice(arr ?[]int) ?[]int {
	if val := arr {
		return val
	}
	return none
}

// --- Quick Sort -------------------------------------------------------------

// Hoare con pivote en el índice central. Recurre solo sobre la partición menor
// e itera la mayor: la pila queda acotada por O(log n).
pub fn quick_sort(mut arr ?[]int) ?[]int {
	mut v := unwrap_slice(arr) or { return none }
	quick_sort_in_place(mut v)
	return v
}

// Reordena in situ el slice recibido, que comparte datos con el array original.
fn quick_sort_in_place(mut values []int) {
	if values.len > 1 {
		quick_sort_range(mut values, 0, values.len - 1)
	}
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
	mut v := unwrap_slice(arr) or { return none }
	if !heap_sort_in_place(mut v) {
		return none
	}
	return v
}

// Extrae el máximo repetidas veces: deja el array ordenado in situ.
fn heap_sort_in_place(mut values []int) bool {
	n := values.len
	if n > 1 {
		heap_build(mut values) or { return false }
		mut last := n - 1
		for last > 0 {
			swap_items(mut values, 0, last)
			sift_down(mut values, last, 0) or { return false }
			last--
		}
	}
	return true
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
	llrb_insert(mut tree.root, value)
	blacken(mut tree.root)
}

fn is_red(node ?&Node) bool {
	if n := node {
		return n.color
	}
	return false
}

// Rotación izquierda. V no admite crear alias mutables sobre referencias
// inmutables, así que la rotación reconstruye los dos nodos implicados en lugar
// de reenganchar punteros: el hijo derecho hereda el color del que asciende y el
// nodo que baja queda rojo.
fn rotate_left(node ?&Node) ?&Node {
	n := node or { return none }
	r := n.right or { return node }
	return &Node{
		key: r.key
		count: r.count
		color: n.color
		left: &Node{
			key: n.key
			count: n.count
			color: true
			left: n.left
			right: r.left
		}
		right: r.right
	}
}

// Rotación derecha con la misma reconstrucción que rotate_left.
fn rotate_right(node ?&Node) ?&Node {
	n := node or { return none }
	l := n.left or { return node }
	return &Node{
		key: l.key
		count: l.count
		color: n.color
		left: l.left
		right: &Node{
			key: n.key
			count: n.count
			color: true
			left: l.right
			right: n.right
		}
	}
}

// Invierte el color del nodo enlazado (no hace nada si el enlace está vacío).
fn flip_color(mut node ?&Node) {
	if node != none {
		node.color = !node.color
	}
}

fn blacken(mut node ?&Node) {
	if node != none {
		node.color = false
	}
}

// Inserción LLRB 2-3 de referencia, sin enlaces al padre. Escribe la raíz del
// subárbol en el enlace mutable recibido, que puede quedar roja: ennegrecerla
// es tarea de rb_insert.
fn llrb_insert(mut node ?&Node, value int) {
	if node == none {
		node = &Node{
			key: value
			count: 1
			color: true
		}
		return
	}
	if value < node.key {
		llrb_insert(mut node.left, value)
	} else if value > node.key {
		llrb_insert(mut node.right, value)
	} else {
		node.count++
	}
	if is_red(node.right) && !is_red(node.left) {
		rotated := rotate_left(node) or { return }
		node = rotated
	}
	if is_red(node.left) {
		if left := node.left {
			if is_red(left.left) {
				rotated := rotate_right(node) or { return }
				node = rotated
			}
		}
	}
	if is_red(node.left) && is_red(node.right) {
		node.color = !node.color
		flip_color(mut node.left)
		flip_color(mut node.right)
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
