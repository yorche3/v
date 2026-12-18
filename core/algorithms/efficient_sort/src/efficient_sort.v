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

pub fn quick_sort(mut arr ?[]int) ?[]int {
	return none
}

pub fn merge_sort(arr ?[]int) ?[]int {
	return none
}

pub fn heap_sort(mut arr ?[]int) ?[]int {
	return none
}

pub fn red_black_tree_sort(arr ?[]int) ?[]int {
	return none
}

pub fn heap_build(mut arr []int) ?[]int {
	return none
}

pub fn sift_down(mut arr []int, n int, root int) ?[]int {
	return none
}

pub fn rb_empty() &RbTree {
	return &RbTree{}
}

pub fn rb_insert(mut tree RbTree, value int) {
}

pub fn rb_to_sequence(tree &RbTree) []int {
	return []
}

pub fn rb_root(tree &RbTree) ?&Node {
	return none
}

pub fn rb_key(node &Node) int {
	return 0
}

pub fn rb_count(node &Node) int {
	return 0
}

pub fn rb_is_red(node &Node) bool {
	return false
}

pub fn rb_left(node &Node) ?&Node {
	return none
}

pub fn rb_right(node &Node) ?&Node {
	return none
}
