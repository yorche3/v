# Efficient Sort — V

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **V** 0.5.2, con el framework de pruebas integrado (`v test` + `assert`) y `v fmt` como verificador de estilo.

**ES:** Cuatro ordenamientos escritos a mano sobre slices de enteros (`[]int`): `quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort`. La ausencia se representa con `?[]int` y `none`, que distingue `absent` de la secuencia vacía `[]`. Quick y heap ordenan **in situ** y devuelven el mismo slice; merge y rojo-negro devuelven un slice nuevo sin tocar la entrada. El árbol es un LLRB 2-3 propio, con un `Node` de clave, contador, color e hijos, y una superficie pública de inspección (`heap_build`, `sift_down`, `rb_*`) que la suite usa para comprobar invariantes.

**EN:** Four hand-written sorts over integer slices (`[]int`): `quick_sort`, `merge_sort`, `heap_sort`, and `red_black_tree_sort`. Absence is represented by `?[]int` and `none`, which separates `absent` from the empty sequence `[]`. Quick and heap sort **in place** and return the same slice; merge and red-black return a new slice without touching the input. The tree is an own LLRB 2-3 with a `Node` holding key, count, colour, and children, plus a public inspection surface (`heap_build`, `sift_down`, `rb_*`) that the suite uses to check invariants.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`v.mod`](v.mod) | Manifiesto del módulo: `name: 'efficient_sort'`, versión `0.1.0`, licencia MIT y sin dependencias. El nombre es el que resuelve `import efficient_sort.src as es`. / Module manifest: `name: 'efficient_sort'`, version `0.1.0`, MIT licence, and no dependencies. The name is what `import efficient_sort.src as es` resolves. |
| [`src/efficient_sort.v`](src/efficient_sort.v) | `module src` (356 líneas): las cuatro operaciones del contrato, los helpers internos y la superficie de inspección `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence` y `rb_*`. / `module src` (356 lines): the four contract operations, internal helpers, and the inspection surface `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence`, and `rb_*`. |
| [`tests/efficient_sort_test.v`](tests/efficient_sort_test.v) | Suite integrada (247 líneas): 8 funciones `test_*` y 39 `assert`. / Integrated suite (247 lines): 8 `test_*` functions and 39 `assert` statements. |
| [`.editorconfig`](.editorconfig) | UTF-8, fin de línea LF, salto final y tabuladores en `*.v`. / UTF-8, LF line endings, final newline, and tabs in `*.v`. |
| [`.gitattributes`](.gitattributes) | Normaliza fin de línea y declara `linguist-language=V` para `*.v`, `*.vv`, `*.vsh` y `v.mod`. / Normalises line endings and declares `linguist-language=V` for `*.v`, `*.vv`, `*.vsh`, and `v.mod`. |
| [`.gitignore`](.gitignore) | Ejecutables y artefactos nativos (`main`, `efficient_sort`, `*.exe`, `*.so`, `*.dylib`…), `bin/` y `modules/`. / Executables and native artifacts (`main`, `efficient_sort`, `*.exe`, `*.so`, `*.dylib`…), `bin/`, and `modules/`. |

```text
efficient_sort/
├── v.mod
├── .editorconfig
├── .gitattributes
├── .gitignore
├── src/
│   └── efficient_sort.v        # module src: 4 operaciones + helpers + superficie rb_*
├── tests/
│   └── efficient_sort_test.v   # 8 funciones test_*
└── README.md
```

**ES:** El layout real se desvía de la «Ubicación esperada» de la especificación en dos puntos: la carpeta de pruebas se llama `tests/`, la que crea `v init --lib`, en lugar de `test/`; y no existe `run_tests.ext` porque V descubre los ficheros `tests/*_test.v` y ejecuta automáticamente sus funciones `test_*`. El fuente sí vive en `src/efficient_sort.v` y la suite en `tests/efficient_sort_test.v`, como pide la especificación.

**EN:** The real layout deviates from the specification's "Expected Location" in two points: the test folder is `tests/`, the one `v init --lib` creates, instead of `test/`; and there is no `run_tests.ext` because V discovers `tests/*_test.v` files and runs their `test_*` functions automatically. The source does live in `src/efficient_sort.v` and the suite in `tests/efficient_sort_test.v`, as the specification requires.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El andamiaje se creó con la herramienta que fija la guía de inicialización para V, `v init --lib` (no interactiva), que genera `v.mod`, `.editorconfig`, `.gitattributes`, `.gitignore`, un `efficient_sort.v` en la raíz y `tests/`. Después se creó `src/` a mano y el código pasó a `src/efficient_sort.v` como `module src`; el traslado obliga a cambiar el import a `efficient_sort.src`, no basta renombrar carpetas. No hay ejecutable ni `main`: el módulo es una biblioteca con cuatro funciones públicas.

**EN:** The scaffolding was created with the tool the initialisation guide fixes for V, `v init --lib` (non-interactive), which writes `v.mod`, `.editorconfig`, `.gitattributes`, `.gitignore`, an `efficient_sort.v` at the root, and `tests/`. Then `src/` was created by hand and the code moved to `src/efficient_sort.v` as `module src`; that move requires updating the import to `efficient_sort.src`, renaming folders alone is not enough. There is no executable or `main`: the module is a library with four public functions.

### Inicialización / Initialization

```bash
v init --lib                          # v.mod, .editorconfig, .gitattributes, .gitignore y tests/
mkdir -p src tests                    # src/ a mano; el import pasa a efficient_sort.src
```

**ES:** El andamiaje se tomó de las bases del lenguaje por su forma, no por su dominio: de [`data_structures_basics`](../data_structures_basics/) el módulo `src` con `module src`, la carpeta de pruebas y el manifiesto; de [`numbers`](../../foundations/numbers/) el estilo de funciones `test_*` con `assert` y la comprobación con `v fmt`. Ninguna base aporta el dominio de 08: la ausencia como `?[]int`/`none`, los duplicados, los negativos y la superficie de inspección vienen de la especificación.

**EN:** The scaffolding was taken from the language's bases for its shape, not its domain: from [`data_structures_basics`](../data_structures_basics/) the `src` module layout, the test folder, and the manifest; from [`numbers`](../../foundations/numbers/) the style of `test_*` functions with `assert` and the `v fmt` check. Neither base supplies 08's domain: absence as `?[]int`/`none`, duplicates, negatives, and the inspection surface come from the specification.

---

## 📄 Configuración clave / Key Configuration

### `v.mod` — manifiesto del módulo / module manifest

```v
Module {
	name: 'efficient_sort'
	description: 'Ordenamientos eficientes: quick, merge, heap y árbol rojo-negro'
	version: '0.1.0'
	license: 'MIT'
	dependencies: []
}
```

**ES:** El nombre `efficient_sort` coincide con el directorio del módulo, que es lo que resuelve `import efficient_sort.src as es`. El manifiesto no declara dependencias: la suite y el verificador usan solo el compilador y la biblioteca estándar.

**EN:** The name `efficient_sort` matches the module directory, which is what `import efficient_sort.src as es` resolves. The manifest declares no dependencies: the suite and the verifier use only the compiler and the standard library.

### `src/efficient_sort.v` — contrato e implementación / contract and implementation

**ES:** `module src` declara dos tipos públicos, `Node` (con `@[heap]`, porque los nodos se crean con `&Node{...}` y deben sobrevivir al bloque que los crea) y `RbTree`; las cuatro operaciones del contrato; y la superficie de inspección de la Vía B. El dominio es `[]int` y la ausencia es `?[]int` con `none`. Ningún camino usa valores centinela (`-1`, `0`, `false`) para representar ausencia o éxito.

**EN:** `module src` declares two public types, `Node` (marked `@[heap]`, because nodes are created with `&Node{...}` and must outlive the block that creates them) and `RbTree`; the four contract operations; and the Path B inspection surface. The domain is `[]int` and absence is `?[]int` with `none`. No path uses sentinel values (`-1`, `0`, `false`) for absence or success.

### Suite de pruebas / Test suite

**ES:** `tests/efficient_sort_test.v` importa `efficient_sort.src as es`, declara `SortCase` (`struct` en la línea 9) y la tabla `sort_cases` (línea 15) con los diez casos de ordenamiento de la especificación, y agrupa las pruebas en ocho funciones `test_*`: cuatro de ordenamiento (una por algoritmo, con envoltorios `quick_variant`, `heap_variant`, `merge_variant` y `rb_variant` que adaptan `mut []int → ?[]int`), una de ausencia frente a vacío, una de invariantes del heap, una de invariantes del árbol y una del árbol vacío. El helper `assert_sort_cases` (línea 46) recorre la tabla y comprueba orden, longitud, estado de la entrada e identidad de datos.

**EN:** `tests/efficient_sort_test.v` imports `efficient_sort.src as es`, declares `SortCase` (`struct` at line 9) and the `sort_cases` table (line 15) with the specification's ten sorting cases, and groups the tests in eight `test_*` functions: four sorting ones (one per algorithm, with `quick_variant`, `heap_variant`, `merge_variant`, and `rb_variant` wrappers adapting `mut []int → ?[]int`), one for absence versus empty, one for heap invariants, one for tree invariants, and one for the empty tree. Helper `assert_sort_cases` (line 46) walks the table and checks order, length, input state, and data identity.

---

## 🚀 Compilación y ejecución / Build & Run

### Requisitos / Requirements

**ES:** V 0.5.2 (`v version` → `V 0.5.2 76c0d94`), instalado en la ruta de usuario y cargado desde el perfil de la shell. No hay dependencias que instalar ni paso de compilación separado para las pruebas.

**EN:** V 0.5.2 (`v version` → `V 0.5.2 76c0d94`), installed under the user path and loaded from the shell profile. There are no dependencies to install and no separate build step for the tests.

### Ejecutar las pruebas / Run tests

```bash
cd v/core/algorithms/efficient_sort
v test .
```

**Salida real / Actual output:**

```text
---- Testing... ----------------------------------------------------------------
OK       1.746 ms ~/programming_languages/v/core/algorithms/efficient_sort/tests/efficient_sort_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 3115 ms, on 1 job. Comptime: 3109 ms. Runtime: 1 ms.
```

**ES:** El runner oficial del sprint (`scripts/data/v_test.sh`) ejecuta `v test .` en el directorio del módulo: `test_exit=0`, veredicto verde, registrado en el acta `docs/evidence/algorithms/efficient_sort/v.md`. `v test` cuenta **ficheros de test** (`1 passed, 1 total`), no aserciones: la suite tiene 8 funciones `test_*` y 39 `assert`.

**EN:** The sprint's official runner (`scripts/data/v_test.sh`) runs `v test .` in the module directory: `test_exit=0`, green verdict, recorded in the evidence file `docs/evidence/algorithms/efficient_sort/v.md`. `v test` counts **test files** (`1 passed, 1 total`), not assertions: the suite has 8 `test_*` functions and 39 `assert` statements.

### Verificador y comprobaciones de compilación / Verifier and compilation checks

```bash
v fmt -verify src                         # sin salida / no output  (exit 0)
v -check tests/efficient_sort_test.v      # exit 0
v -shared -o /tmp/es_probe.so src/efficient_sort.v   # exit 0
```

**ES:** `v fmt -verify src` es el verificador del catálogo (`verify_exit=0`, sin salida). Las otras dos comprobaciones se ejecutaron durante el sprint y se conservan aquí porque delimitan el contrato de compilación del fuente: `v -check` sobre la suite y la compilación del módulo como biblioteca compartida (`v -shared`), que rechaza los smartcast y alias mutables que `v test` tolera.

**EN:** `v fmt -verify src` is the catalogue verifier (`verify_exit=0`, no output). The other two checks were run during the sprint and are kept here because they delimit the source's compilation contract: `v -check` over the suite and building the module as a shared library (`v -shared`), which rejects the smartcasts and mutable aliases that `v test` tolerates.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort(mut arr ?[]int)` (línea 40) | `?[]int → ?[]int` | $O(n \log n)$ promedio, $O(n^2)$ peor / average, worst | Hoare con pivote central; recursión sobre la partición menor y bucle sobre la mayor (pila $O(\log n)$); **in situ**, devuelve el mismo slice. |
| `merge_sort(arr ?[]int)` (línea 92) | `?[]int → ?[]int` | $O(n \log n)$ en todos los casos / in all cases | Top-down; fusión estable al preferir la cabeza izquierda en empate; devuelve slice nuevo y preserva la entrada; $O(n)$ auxiliar. |
| `heap_sort(mut arr ?[]int)` (línea 134) | `?[]int → ?[]int` | $O(n \log n)$ peor / worst | Max-heap plano en el propio slice con `sift_down` iterativo; $O(1)$ auxiliar; **in situ**, devuelve el mismo slice. |
| `red_black_tree_sort(arr ?[]int)` (línea 198) | `?[]int → ?[]int` | $O(n \log(d + 1))$ inserción, $O(n)$ emisión / insertion, emission | LLRB 2-3 con contador por clave; $O(d)$ nodos y salida de $n$ enteros; devuelve slice nuevo y preserva la entrada. |
| `heap_build(mut arr []int)` (línea 158) | `[]int → ?[]int` | $O(n)$ | Superficie de Vía B; construye el max-heap in situ y devuelve el mismo slice. |
| `sift_down(mut arr []int, n int, root int)` (línea 171) | `[]int → ?[]int` | $O(\log n)$ | Superficie de Vía B; `none` si `n > arr.len`, `root < 0` o `root >= n`, sin mutar el array. |
| `rb_empty() &RbTree` (línea 207) | `→ &RbTree` | $O(1)$ | Árbol vacío; `rb_root` devuelve `none` y `rb_to_sequence` devuelve `[]int{}`. |
| `rb_insert(mut tree RbTree, value int)` (línea 212) | `→` | $O(\log(d + 1))$ | Inserta la clave, repara el camino y ennegrece la raíz. |
| `rb_to_sequence(tree &RbTree) []int` (línea 328) | `→ []int` | $O(n)$ | Recorrido in-order; emite cada clave `count` veces con `<<` (amortizado $O(1)$). |
| `rb_root`, `rb_key`, `rb_count`, `rb_is_red`, `rb_left`, `rb_right` (líneas 334–354) | `→ ?&Node`, `int`, `bool` | $O(1)$ | Inspectores de solo lectura que usa la suite para comprobar las invariantes. |

**ES:** Las cotas son las de referencia de la especificación, con comparaciones y operaciones de almacenamiento de coste constante. Quick y heap no reservan memoria auxiliar apreciable pero admiten $O(n^2)$ en el peor caso (quick) y no son estables; merge es estable y paga $O(n)$ de buffer; el árbol paga $O(d)$ nodos más la salida.

**EN:** The bounds are the specification's reference ones, assuming constant-cost comparisons and storage operations. Quick and heap allocate no noticeable auxiliary memory but quick admits $O(n^2)$ in the worst case, and neither is stable; merge is stable and pays an $O(n)$ buffer; the tree pays $O(d)$ nodes plus the output.

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** El pivote no coloca cada elemento en su posición definitiva: solo permite separar. `partition` (línea 69) mantiene dos regiones —izquierda con valores `<= pivot`, derecha con valores `>= pivot`— y una zona pendiente entre los índices `i` y `j`. Avanza `i` mientras `data[i] < pivot` y retrocede `j` mientras `data[j] > pivot`; si `i < j` intercambia los dos valores con `swap_items` y ambos índices avanzan, incluso cuando los valores son iguales, así que los duplicados no bloquean el proceso. Cuando los índices se cruzan devuelve `j`, una frontera con `low <= j < high` que **no** es la posición final del pivote. La invariante es que al salir no queda ninguna pareja «valor grande a la izquierda, valor pequeño a la derecha»: todo lo que hay a la izquierda de la frontera es menor o igual que todo lo que hay a su derecha. El pivote es `data[low + (high - low) / 2]`, el elemento central, que no tiene por qué ser la mediana de los valores.

**EN:** The pivot does not place every item at its final position: it only separates. `partition` (line 69) keeps two regions —left with values `<= pivot`, right with values `>= pivot`— and a pending zone between indices `i` and `j`. It advances `i` while `data[i] < pivot` and moves `j` back while `data[j] > pivot`; if `i < j` it swaps both values with `swap_items` and both indices move, even on equal values, so duplicates cannot stall the process. When the indices cross it returns `j`, a boundary with `low <= j < high` that is **not** the pivot's final position. The invariant is that on exit no pair "large value on the left, small value on the right" remains: everything left of the boundary is less than or equal to everything on its right. The pivot is `data[low + (high - low) / 2]`, the middle element, which need not be the median value.

**ES:** Terminación y coste: `quick_sort_range` (línea 53) llama `partition`, recurre sobre la partición **menor** e itera la mayor con `lo = p + 1` o `hi = p`. Cada subproblema es estrictamente menor que el anterior, así que se llega a rangos de cero o un elemento (el caso base es no entrar en el bucle), y la pila queda acotada por $O(\log n)$ aunque la partición sea muy desequilibrada. Una partición cuesta $O(n)$; con divisiones comparables salen $\log_2 n$ niveles y $O(n \log n)$ trabajo, mientras que una secuencia ya ordenada con un pivote central desequilibrado puede acumular $O(n^2)$.

**EN:** Termination and cost: `quick_sort_range` (line 53) calls `partition`, recurses on the **smaller** partition, and iterates the larger one with `lo = p + 1` or `hi = p`. Every subproblem is strictly smaller than the previous one, so ranges of zero or one element are reached (the base case is not entering the loop), and the stack is bounded by $O(\log n)$ even for a very unbalanced partition. Partitioning costs $O(n)$; comparable splits give $\log_2 n$ levels and $O(n \log n)$ work, whereas an already sorted sequence with an unbalanced middle pivot can accumulate $O(n^2)$.

**ES:** Ejemplo razonado sobre `[2, 3, 1]`: con `low = 0`, `high = 2`, el pivote es `data[1] = 3`. `i` avanza hasta `1` porque `2 < 3` y se detiene en `3`; `j` se queda en `2` porque `1 > 3` es falso. Como `i < j`, se intercambian `data[1]` y `data[2]`: el array queda `[2, 1, 3]`, `i = 2` y `j = 1`, y al cruzarse `partition` devuelve `1`. La llamada `quick_sort_range(0, 2)` pide `p = 1`: `p - lo = 1` no es menor que `hi - p - 1 = 0`, así que itera sobre la partición mayor `(p + 1, hi) = (2, 2)` —rango vacío— y deja `hi = p = 1` para resolver la parte izquierda `(0, 1)`. En `[2, 1]` el pivote es `data[0] = 2`; `i` se detiene en `0` y `j` en `1`, se intercambian y la frontera es `0`: `lo = 1` y el bucle `lo < hi` termina. Resultado `[1, 2, 3]`.

**EN:** Worked example over `[2, 3, 1]`: with `low = 0`, `high = 2`, the pivot is `data[1] = 3`. `i` advances to `1` because `2 < 3` and stops at `3`; `j` stays at `2` because `1 > 3` is false. Since `i < j`, `data[1]` and `data[2]` are swapped: the array becomes `[2, 1, 3]`, `i = 2`, `j = 1`, and once they cross `partition` returns `1`. The call `quick_sort_range(0, 2)` gets `p = 1`: `p - lo = 1` is not lower than `hi - p - 1 = 0`, so it iterates the larger partition `(p + 1, hi) = (2, 2)` —an empty range— and sets `hi = p = 1` to solve the left part `(0, 1)`. On `[2, 1]` the pivot is `data[0] = 2`; `i` stops at `0` and `j` at `1`, they are swapped and the boundary is `0`: `lo = 1` and the `lo < hi` loop ends. Result `[1, 2, 3]`.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** Merge no adivina un pivote: divide por tamaño hasta piezas trivialmente ordenadas y resuelve el problema de unir dos secuencias ya ordenadas. `merge_sort_values` (línea 97) corta en `mid = values.len / 2` y devuelve `values.clone()` cuando hay cero o un elemento, de modo que la entrada nunca se reutiliza como salida. La invariante de la fusión dice que la salida escrita está ordenada y contiene exactamente los elementos ya consumidos de ambas partes: cada cabeza es el mínimo de su propia parte, así que la menor de las dos es el mínimo pendiente global. `merge_lists` (línea 108) reserva `[]int{cap: left.len + right.len}` y añade con `<<`; al agotarse una parte copia el resto de la otra y, cuando las cabezas empatan, prefiere la izquierda (`<=`), lo que conserva el orden relativo de los apariciones iguales: eso es estabilidad.

**EN:** Merge does not guess a pivot: it divides by size until pieces are trivially sorted and then solves joining two already sorted sequences. `merge_sort_values` (line 97) splits at `mid = values.len / 2` and returns `values.clone()` for zero or one element, so the input is never reused as output. The merge invariant says the written output is sorted and holds exactly the items already consumed from both parts: each head is its own part's minimum, so the smaller of the two is the global remaining minimum. `merge_lists` (line 108) reserves `[]int{cap: left.len + right.len}` and appends with `<<`; when a part is exhausted it copies the rest of the other one, and on ties it prefers the left head (`<=`), preserving the relative order of equal items: that is stability.

**ES:** Coste: cada nivel consume $O(n)$ valores y la división por mitades produce $O(\log n)$ niveles con cualquier orden inicial, así que el tiempo es $O(n \log n)$ siempre; el buffer auxiliar es $O(n)$ y la salida devuelta es otro slice con los mismos enteros. Ejemplo sobre `[4, 1, 3, 2]`: se divide en `[4, 1]` y `[3, 2]`, que a su vez se dividen en `[4]`, `[1]`, `[3]` y `[2]`; las fusiones devuelven `[1, 4]` y `[2, 3]`; la última fusión compara `1` con `2` y toma `1`, luego `2`, `3` y `4`, dejando `[1, 2, 3, 4]`. La entrada original sigue siendo `[4, 1, 3, 2]`.

**EN:** Cost: each level consumes $O(n)$ values and halving produces $O(\log n)$ levels for any initial order, so time is always $O(n \log n)$; the auxiliary buffer is $O(n)$ and the returned output is another slice with the same integers. Example over `[4, 1, 3, 2]`: it splits into `[4, 1]` and `[3, 2]`, which split into `[4]`, `[1]`, `[3]`, and `[2]`; the merges return `[1, 4]` and `[2, 3]`; the final merge compares `1` with `2` and takes `1`, then `2`, `3`, `4`, leaving `[1, 2, 3, 4]`. The original input stays `[4, 1, 3, 2]`.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Una cola FIFO atiende por llegada y una cola de prioridad por prioridad; el heap es la base de la segunda. Un max-heap garantiza solo que cada padre es `>=` sus hijos, y por transitividad la raíz es un máximo de todo el árbol; el orden entre hermanos es libre. Como el árbol es completo, se guarda de forma implícita en el propio slice: los hijos de `current` son `2 * current + 1` y `2 * current + 2`, sin objetos `Node`. `sift_down` (línea 171) recibe subárboles hijos que ya son heaps: si el padre es menor que su hijo **mayor**, lo intercambia y el único defecto posible queda más abajo; cada paso desciende y termina en una hoja o en un padre lo bastante grande. El bucle `for current < half` con `half = n / 2` usa que, cuando `current < n / 2`, el hijo izquierdo existe siempre.

**EN:** A FIFO queue serves by arrival and a priority queue by priority; a heap underpins the second. A max-heap only guarantees each parent is `>=` its children, and by transitivity the root is a maximum of the whole tree; siblings need no order. Because the tree is complete, it is stored implicitly in the slice itself: the children of `current` are `2 * current + 1` and `2 * current + 2`, with no `Node` objects. `sift_down` (line 171) receives child subtrees that are already heaps: if the parent is smaller than its **larger** child, it swaps them and the only possible defect lies further down; each step descends and ends at a leaf or at a sufficiently large parent. The loop `for current < half` with `half = n / 2` uses that whenever `current < n / 2`, the left child always exists.

**ES:** `heap_build` (línea 158) recorre los últimos padres hacia arriba (`mut i := n / 2`, decremento antes de bajar): cuando toca bajar desde `i`, sus hijos ya son heaps. No cuesta $O(n \log n)$ sino $O(n)$, porque cerca de la mitad de los nodos son hojas, un cuarto solo puede bajar un nivel, etc. `heap_sort_in_place` (línea 143) ordena extrayendo: intercambia la raíz máxima con `last` y baja `last`, manteniendo la invariante «prefijo heap, sufijo ordenado, todo valor del prefijo `<=` todo valor del sufijo». Hay $O(n)$ extracciones de $O(\log n)$ cada una.

**EN:** `heap_build` (line 158) walks the last parents upwards (`mut i := n / 2`, decrementing before sifting): by the time it sifts from `i`, its children are already heaps. It costs $O(n)$, not $O(n \log n)$, because about half the nodes are leaves, a quarter can descend only one level, and so on. `heap_sort_in_place` (line 143) sorts by extraction: it swaps the maximum root with `last` and decrements `last`, keeping the invariant "heap prefix, sorted suffix, every prefix value `<=` every suffix value". There are $O(n)$ extractions of $O(\log n)$ each.

**ES:** Ejemplo razonado sobre `[2, 1, 3]`: `heap_build` con `n = 3` fija `i = 1`, decrementa a `0` y llama `sift_down(3, 0)`; `half = 1`, así que el bucle entra una vez: el hijo izquierdo es `1` con valor `1`, que no supera a `2`; el hijo derecho es `2` con valor `3`, que sí lo supera, y `largest = 2`. Se intercambian `0` y `2` y el array queda `[3, 1, 2]`. En la extracción se cambia la raíz con la última posición activa: `[2, 1 | 3]`, y `sift_down(2, 0)` ya no puede bajar porque `half = 1` y `current = 0` solo tiene al hijo `1` con valor `1`, que no supera a `2`. Después se cambia `0` con `1` y `sift_down(1, 0)` no entra en el bucle: `[1 | 2, 3]`, es decir `[1, 2, 3]`. El in-order del heap `[3, 1, 2]` daría `1, 3, 2`, que no está ordenado: por eso se ordena extrayendo.

**EN:** Worked example over `[2, 1, 3]`: `heap_build` with `n = 3` sets `i = 1`, decrements to `0`, and calls `sift_down(3, 0)`; `half = 1`, so the loop runs once: the left child is `1` with value `1`, which does not exceed `2`; the right child is `2` with value `3`, which does, so `largest = 2`. Positions `0` and `2` are swapped and the array becomes `[3, 1, 2]`. Extraction swaps the root with the last active position: `[2, 1 | 3]`, and `sift_down(2, 0)` cannot descend because `half = 1` and `current = 0` only has child `1` with value `1`, which does not exceed `2`. Then `0` and `1` are swapped and `sift_down(1, 0)` does not enter the loop: `[1 | 2, 3]`, that is `[1, 2, 3]`. The in-order of heap `[3, 1, 2]` would be `1, 3, 2`, which is not sorted: hence sorting by extraction.

### Rojo-negro y LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** El `Node` propio (línea 4) guarda `key`, `count` (multiplicidad positiva de la clave, no tamaño del subárbol), `color` como `bool` —`true` es rojo, el enlace entrante en LLRB— y los hijos `left` y `right` como `?&Node`, donde `none` es la hoja ausente. No hay enlace al padre. Las invariantes que la suite comprueba tras **cada** inserción son: orden ABB con cotas de los ancestros, raíz negra, ausencia de enlaces rojo-rojo, ausencia de enlace rojo derecho (LLRB 2-3), igual altura negra en todos los caminos y contadores positivos cuya suma coincide con las inserciones.

**EN:** The own `Node` (line 4) stores `key`, `count` (the key's positive multiplicity, not the subtree size), `color` as a `bool` —`true` is red, the incoming link in LLRB— and the children `left` and `right` as `?&Node`, where `none` is the absent leaf. There is no parent link. The invariants the suite checks after **each** insertion are: BST order against ancestor bounds, black root, no red-red links, no right red link (LLRB 2-3), equal black height on every path, and positive counts whose sum matches the insertions.

**ES:** `llrb_insert` (línea 281) recorre el enlace mutable recibido: si está vacío crea un nodo rojo; si la clave es menor o mayor baja por `node.left` o `node.right`; si es igual incrementa `node.count`, que es lo que conserva los duplicados. A la vuelta repara en ese orden: si el enlace derecho es rojo y el izquierdo negro, `rotate_left` (línea 228); si hay dos rojos encadenados por la izquierda, `rotate_right` (línea 247); si ambos hijos son rojos, invierte el color del nodo y el de sus hijos (`flip_color`, línea 266). Las rotaciones reconstruyen los dos nodos implicados y conservan por qué son necesarias: una rotación no cambia la secuencia in-order, solo la inclinación del enlace rojo; la recoloración devuelve la misma altura negra a los dos caminos. Al terminar, `rb_insert` (línea 212) llama `blacken` (línea 272) sobre la raíz, que es el único nodo que puede quedar rojo al final de la inserción.

**EN:** `llrb_insert` (line 281) walks the mutable link it receives: if empty, it creates a red node; if the key is smaller or larger it descends through `node.left` or `node.right`; if equal it increments `node.count`, which is what preserves duplicates. On the way back it repairs in this order: if the right link is red and the left one black, `rotate_left` (line 228); if two reds are chained on the left, `rotate_right` (line 247); if both children are red, it flips the colour of the node and its children (`flip_color`, line 266). Rotations rebuild the two nodes involved and keep what makes them necessary: a rotation does not change the in-order sequence, only the tilt of the red link; recolouring restores the same black height on both paths. At the end, `rb_insert` (line 212) calls `blacken` (line 272) on the root, the only node that may still be red when insertion finishes.

**ES:** Ejemplo razonado sobre `[1, 2]`: insertar `1` crea la raíz roja; `blacken` la deja negra. Insertar `2` baja por la derecha (`2 > 1`) y crea el nodo rojo `2` como hijo derecho: hay enlace rojo a la derecha, así que `rotate_left` sube `2` a la raíz (con el color que tenía `1`, negro) y deja `1` como hijo izquierdo rojo. No hay dos rojos encadenados ni dos hijos rojos, y `blacken` mantiene la raíz `2` negra. La secuencia in-order es `1, 2`. Con `[3, 2, 1]` el enlace rojo nace a la izquierda y `rotate_right` sube el `2`; con `[2, 2, 1, 3, 2]` las tres apariciones de `2` viven en un solo nodo con `count = 3` y la emisión las produce tres veces.

**EN:** Worked example over `[1, 2]`: inserting `1` creates the red root; `blacken` leaves it black. Inserting `2` descends right (`2 > 1`) and creates red node `2` as a right child: there is a red link on the right, so `rotate_left` lifts `2` to the root (with the colour `1` had, black) and leaves `1` as a red left child. There are no chained reds and no two red children, and `blacken` keeps root `2` black. The in-order sequence is `1, 2`. With `[3, 2, 1]` the red link appears on the left and `rotate_right` lifts `2`; with `[2, 2, 1, 3, 2]` the three occurrences of `2` live in a single node with `count = 3` and emission produces them three times.

**ES:** Terminación y coste: la inserción desciende por un camino del árbol y las reparaciones no bajan más de una vez, así que termina. Con `d` claves distintas y `n` valores hay $O(d)$ nodos, cada inserción cuesta $O(\log(d + 1))$ y el recorrido `rb_to_sequence` (línea 328) cuesta $O(n)$ porque cada clave se emite `count` veces. La forma es la de un LLRB 2-3: ningún enlace rojo se inclina a la derecha una vez terminada la inserción, y la altura negra es la misma en todos los caminos.

**EN:** Termination and cost: insertion descends along one path of the tree and repairs never go further down than that, so it terminates. With `d` distinct keys and `n` values there are $O(d)$ nodes, each insertion costs $O(\log(d + 1))$, and traversal `rb_to_sequence` (line 328) costs $O(n)$ because each key is emitted `count` times. The shape is that of an LLRB 2-3: no red link tilts right once insertion completes, and black height is the same on every path.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| `?[]int` con `none` como ausencia | Centinela numérico (`-1`) o devolver `[]` | `[]` es una entrada válida y `-1` un entero válido: cualquier centinela colisiona con resultados posibles. El opcional es la única forma que el lenguaje ofrece de comparar `absent` sin ambigüedad, y la especificación lo autoriza por restricción. |
| Heap plano sobre el mismo slice que se ordena | Heap con nodos `&Node` enlazados | El acceso y el intercambio cuestan $O(1)$ y la memoria auxiliar es $O(1)$. Con nodos harían falta $O(n)$ reservas más y cada intercambio sería un intercambio de enlaces. |
| LLRB sin enlace al padre, recursivo | Rojo-negro convencional con `parent` | Menos estado que reparar en cada paso: la inserción solo reescribe el enlace por el que bajó. La altura sigue siendo $O(\log d)$ y la suite verifica la inclinación única de los enlaces rojos. |
| Rotaciones que reconstruyen dos nodos (`&Node{}`) | Reenganchar punteros sobre los nodos existentes | V 0.5.2 rechaza crear alias mutables desde referencias inmutables (`mut x := y`); reconstruir conserva claves, contadores, colores y orden, con dos reservas y $O(1)$ por rotación. La alternativa exigiría `unsafe`, que además hace caer al compilador en otro camino (`-shared`). |
| Helpers `heap_build`, `sift_down`, `rb_*` públicos | Suite dentro de `src/` (Vía A) | El contrato fija `src/` y `tests/` separados, así que se elige la Vía B: la suite verifica invariantes de heap y de árbol desde fuera, con inspectores de solo lectura y no con un booleano opaco. |
| Un solo fichero de suite con 8 funciones `test_*` | Una suite por grupo | V descubre `tests/*_test.v` y ejecuta todas las funciones `test_*`; un solo fichero mantiene los casos en una tabla única y sigue el patrón de las bases del lenguaje. |
| `unwrap_slice` para desenvolver el opcional | Smartcast `if v := arr` o `mut v := arr or { ... }` | Cada una de las dos formas compila en un modo y falla en el otro (`v test` frente a `v -shared`). El helper devuelve la misma cabecera de slice, sin copiar los datos, y pasa ambos. Ver _Adaptaciones idiomáticas_. |

**EN:** The table above pairs each decision with the alternative weighed and the reason. In short: `?[]int`/`none` instead of a sentinel because `[]` and `-1` are valid values; a flat heap over the sorted slice for $O(1)$ access and no extra memory; a parentless recursive LLRB for less repair state; rotations that rebuild two nodes because V 0.5.2 forbids mutable aliases of immutable references; public step helpers for Path B, since the contract separates `src/` and `tests/`; a single suite file because V discovers every `test_*` function anyway; and `unwrap_slice` because the two direct ways to unwrap the optional each fail in one of the two compilation modes.

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` es ausencia conceptual, no la cadena `"absent"` ni `-1` | `?[]int` con `none`; éxito siempre como slice | `[]int` no puede distinguir `absent` de `[]`; la especificación permite `Option`/`Maybe` o representación etiquetada cuando el lenguaje lo exige por restricción propia. Se declara también en _Indicadores de fallo_. |
| Las rotaciones del LLRB reenganchan enlaces sobre nodos mutables | `rotate_left` y `rotate_right` reconstruyen los dos nodos implicados con `&Node{...}` | V 0.5.2 no permite `mut x := y` cuando `y` es una referencia inmutable (un hijo leído de un `?&Node` o de un campo de un valor inmutable). Reconstruir mantiene claves, contadores, colores y secuencia in-order, y cuesta $O(1)$ y dos reservas por rotación. |
| El parámetro mutable opcional se desarrolla con smartcast o con `or { ... }` | `unwrap_slice(arr) or { return none }` en `quick_sort` y `heap_sort` | `if v := arr { ... }` compila con `v test` pero `v -shared` lo rechaza («`v` is immutable», «expects you to return a non reference type `?[]int`»); `mut v := arr or { ... }` es al revés: pasa `-shared` y `v test` exige clonar el array. El helper devuelve la misma cabecera de slice —comparte datos, no copia— y satisface las dos puertas. |
| Vía A o Vía B para verificar invariantes | Vía B con `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence` y los inspectores `rb_root`, `rb_key`, `rb_count`, `rb_is_red`, `rb_left`, `rb_right` | La especificación exige `src/` y `tests/` separados y autoriza estos helpers mínimos de paso e inspección; las invariantes se comprueban en la suite, nunca con un booleano opaco en `src/`. |
| Ubicación esperada `test/` + `run_tests.ext` | `tests/` sin runner | `v init --lib` crea `tests/` y V descubre `tests/*_test.v` y ejecuta sus funciones `test_*`; un runner propio no aportaría nada. |
| Precondiciones de `sift_down` si se expone | `none` sin mutar cuando `n > arr.len`, `root < 0` o `root >= n` | Documentada en el comentario de la función y comprobada fuera de la suite del módulo; la suite solo invoca cotas válidas. |

**ES:** No hay otras desviaciones del pseudocódigo: quick usa Hoare con pivote central y recursión sobre la partición menor, merge es top-down con fusión estable, el heap es plano con `sift_down` iterativo y el árbol es LLRB 2-3 sin enlace al padre, tal como describe la especificación.

**EN:** There are no other deviations from the pseudocode: quick uses Hoare with a middle pivot and recursion on the smaller partition, merge is top-down with a stable merge, the heap is flat with iterative `sift_down`, and the tree is LLRB 2-3 without parent links, as the specification describes.

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` | Entrada `absent` | `none` de `?[]int` | `es.quick_sort(mut absent) == none` |
| `quick_sort`, `heap_sort` | Secuencia vacía `[]` presente | Slice vacío, no `none` | `es.quick_sort(mut ?[]int([])) == []int{}` |
| `sift_down` | `n > arr.len`, `root < 0` o `root >= n` | `none`, sin mutar el array | `es.sift_down(mut v, 9, 0) == none` |
| `rb_root` | Árbol vacío | `none` de `?&Node` | `es.rb_root(es.rb_empty()) == none` |
| `heap_build` | Ninguna con `arr.len >= 0` | Devuelve el mismo slice | — |

**ES:** Una fila por operación del contrato más la fila de la entrada ausente. El indicador es siempre `none`, nunca un booleano ni un código numérico; `none` es distinto de `[]` y de `[0]`, que son entradas y salidas válidas. `rb_left` y `rb_right` usan `none` con el mismo significado (hijo ausente del árbol).

**EN:** One row per contract operation plus the absent-input row. The indicator is always `none`, never a boolean or numeric code; `none` is distinct from `[]` and `[0]`, which are valid inputs and outputs. `rb_left` and `rb_right` use `none` with the same meaning (absent child of the tree).

---

## ✅ Cobertura de pruebas / Test coverage

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `tests/efficient_sort_test.v:15` fila 0, vía `assert_sort_cases` (:46) | Los 4 algoritmos: `test_quick_sort_cases` (:72), `test_merge_sort_cases` (:76), `test_heap_sort_cases` (:80), `test_red_black_tree_sort_cases` (:84). Orden, longitud, entrada y identidad. |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `tests/efficient_sort_test.v:15` fila 1, `assert_sort_cases` (:46) | Los 4 algoritmos; conserva todas las apariciones. |
| Todos iguales / All equal | Sí / Yes | `tests/efficient_sort_test.v:15` fila 2, `assert_sort_cases` (:46) | Los 4 algoritmos; `count` del árbol acumula 3. |
| Ascendente / Ascending | Sí / Yes | `tests/efficient_sort_test.v:15` fila 3, `assert_sort_cases` (:46) | Los 4 algoritmos. |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `tests/efficient_sort_test.v:15` fila 4, `assert_sort_cases` (:46) | Los 4 algoritmos. |
| Secuencia de tamaño impar y par / Odd and even sized sequences | Sí / Yes | `tests/efficient_sort_test.v:15` fila 5, `assert_sort_cases` (:46) | `[3, 1, 2]` y `[4, 2, 1, 3]` para los 4 algoritmos. |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `tests/efficient_sort_test.v:15` fila 6, `assert_sort_cases` (:46) | Los 4 algoritmos. |
| Dos elementos / Two elements | Sí / Yes | `tests/efficient_sort_test.v:15` fila 7, `assert_sort_cases` (:46) | `[2, 1]`, `[1, 2]` y `[1, 1]`. |
| Negativos repetidos / Repeated negatives | Sí / Yes | `tests/efficient_sort_test.v:15` fila 8, `assert_sort_cases` (:46) | Los 4 algoritmos. |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `tests/efficient_sort_test.v:15` fila 9, `assert_sort_cases` (:46) | `[1]` y `[]`, con identidad para quick/heap y contenedor distinto para merge/árbol. |
| Entrada ausente, si es representable / Absent input, if representable | Sí / Yes | `test_absent_input_is_distinct_from_empty` (:88) | `none` en los 4 algoritmos, separado de `[]`, `[0]` y `[-1]` presentes. |
| Heap: propiedad padre ≥ hijos, sufijo ordenado y prefijo ≤ sufijo | Sí / Yes | `test_heap_invariants_odd_and_even_sizes` (:172) → `assert_heap_steps` (:147), `assert_heap_property` (:123), `assert_heap_partition` (:136) | 5 fixtures de tamaños pares e impares (`[12, 11, 13, 5, 6, 7]`, `[3, 1, 2]`, `[4, 2, 1, 3]`, `[9, 8, 7, 6, 5]`, `[4, 10, 3, 5, 1, 4]`): tras construir y tras cada extracción. |
| Árbol: invariantes tras cada inserción | Sí / Yes | `test_red_black_tree_invariants` (:234) → `assert_tree_scenario` (:214) y `check_node` (:186) | `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1, 2, 3, 4, 5, 6, 7]`, `[7, 6, 5, 4, 3, 2, 1]` y `[2, 2, 1, 3, 2]`: orden con cotas de ancestros, raíz negra, sin rojo-rojo, sin enlace rojo derecho, altura negra igual y contadores que suman las inserciones. |
| Árbol vacío | Sí / Yes | `test_red_black_empty_tree` (:243) | `rb_root` devuelve `none` y `rb_to_sequence` devuelve `[]int{}`. |

**ES:** Todo el módulo se apoya en un único fichero de suite (`tests/efficient_sort_test.v`), descubierto y ejecutado por `v test .`: 8 funciones `test_*`, 39 `assert` y una ejecución (`1 passed, 1 total`). Esa cuenta es de **ficheros de test**, no de casos ni de aserciones: los 10 casos de ordenamiento de la tabla se recorren una vez por algoritmo dentro de `assert_sort_cases`; el heap y el árbol añaden sus propios casos en sus grupos. Las filas de heap y árbol no son casos de la tabla de la especificación, sino las invariantes que su sección de casos exige comprobar.

**EN:** The whole module rests on a single suite file (`tests/efficient_sort_test.v`), discovered and run by `v test .`: 8 `test_*` functions, 39 `assert` statements, and one run (`1 passed, 1 total`). That count refers to **test files**, not cases or assertions: the table's 10 sorting cases are walked once per algorithm inside `assert_sort_cases`; heap and tree add their own cases in their groups. The heap and tree rows are not cases from the specification's table but the invariants its test-case section requires checking.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Las rotaciones del LLRB reconstruyen dos nodos por rotación | Dos reservas de memoria por rotación; los nodos sustituidos quedan sin referencia hasta que actúe el recolector de V | Coste $O(1)$ por rotación y sin cambio de coste asintótico. Si una versión futura de V permitiera alias mutables sin `unsafe`, la rotación podría reenganchar punteros. |
| El recorrido in-order y la inserción del árbol son recursivos; V no garantiza optimización de llamada en cola | La pila crece con la altura, $O(\log d)$ en un LLRB equilibrado | La altura negra y la ausencia de enlaces rojos derechos están verificadas en la suite, así que la profundidad se mantiene logarítmica. |
| El camino de rechazo de `sift_down` (cotas inválidas → `none` sin mutar) no lo ejerce la suite del módulo | Esa rama queda sin cobertura dentro de `tests/` | Se comprobó con una verificación externa al sprint; añadir el caso a la suite es un cambio del contrato de pruebas, fuera del alcance de la documentación. |
| El dominio es `int` | El módulo no sirve para otros tipos de clave ni para comparadores externos | La especificación fija `[]int`; una versión genérica (`Node[T]`, `quick_sort[T]`) es un ejercicio posterior. |

**ES:** Ninguna de estas limitaciones incumple el contrato: todas nacen de restricciones del lenguaje o del alcance de la fase.

**EN:** None of these limitations breaks the contract: they all come from language restrictions or from the phase's scope.

---

## 📝 Notas de implementación / Implementation Notes

**ES:** El punto delicado de esta implementación es la **mutabilidad** de V 0.5.2:

- V no permite crear un alias mutable a partir de una referencia inmutable: `mut x := y` falla con «use `mut array2 := array1.clone()` instead of `mut array2 := array1`» o con «`y` is immutable, cannot have a mutable reference to an immutable object». Eso afecta a todo lo que se lee de un opcional o de un campo de un valor de solo lectura.
- Un parámetro `mut arr ?[]int` tiene dos formas de desenvolvimiento que **no** son intercambiables: `if v := arr { ... }` compila con `v test` pero `v -shared` lo rechaza, y `mut v := arr or { ... }` pasa `v -shared` pero `v test` pide clonar el array. `unwrap_slice` (línea 29) devuelve la misma cabecera de slice —mismos datos, sin copiar— y satisface las dos puertas; los wrappers `quick_sort_in_place` (línea 47) y `heap_sort_in_place` (línea 143) reciben el slice ya mutable.
- El LLRB no usa alias mutables: `llrb_insert` (línea 281) recibe el **enlace** como parámetro mutable (`mut node ?&Node`) y escribe en él la raíz del subárbol, de modo que la recursión `llrb_insert(mut node.left, value)` actualiza el campo del padre sin copiar el nodo. `flip_color` (línea 266) y `blacken` (línea 272) operan igual sobre un enlace, y las rotaciones reconstruyen los dos nodos porque la alternativa (reenganchar punteros sobre nodos inmutables) es lo que V rechaza.
- `Node` lleva `@[heap]` (línea 3) porque se crea con `&Node{...}`: sin esa marca V avisaría de devolver la dirección de una variable local. La memoria la gestiona el recolector de V por defecto; el módulo no libera nada a mano.
- El heap es plano y usa aritmética de índices sobre el propio slice; `sift_down` (línea 171) valida `n > arr.len`, `root < 0` y `root >= n` antes de tocar nada y usa `half = n / 2` para garantizar que el hijo izquierdo existe.
- Recursión: V no garantiza TCO. Quick limita la pila a $O(\log n)$ iterando la partición mayor; merge y el árbol son recursivos con profundidad $O(\log n)$; `append_in_order` (línea 318) recorre el árbol en profundidad y añade con `<<` ($O(1)$ amortizado).
- Convenciones de la suite: `v test` descubre `tests/*_test.v` y ejecuta las funciones `test_*`; los envoltorios `quick_variant` (:28), `heap_variant` (:33), `merge_variant` (:38) y `rb_variant` (:42) adaptan la firma `mut []int` a `?[]int` para recorrer la tabla de casos con una sola función de aserción. La identidad de datos se comprueba con `voidptr(result.data) == voidptr(input.data)` solo cuando la entrada no está vacía: en V todos los slices vacíos tienen `data == 0`, así que dos slices vacíos distintos comparan igual.

**EN:** The delicate point of this implementation is V 0.5.2's **mutability**:

- V does not allow creating a mutable alias from an immutable reference: `mut x := y` fails with "use `mut array2 := array1.clone()` instead of `mut array2 := array1`" or with "`y` is immutable, cannot have a mutable reference to an immutable object". That affects everything read from an optional or from a field of a read-only value.
- A `mut arr ?[]int` parameter has two unwrapping forms that are **not** interchangeable: `if v := arr { ... }` compiles under `v test` but `v -shared` rejects it, and `mut v := arr or { ... }` passes `v -shared` but `v test` demands cloning the array. `unwrap_slice` (line 29) returns the same slice header —same data, no copy— and satisfies both gates; wrappers `quick_sort_in_place` (line 47) and `heap_sort_in_place` (line 143) receive the slice already mutable.
- The LLRB uses no mutable aliases: `llrb_insert` (line 281) receives the **link** as a mutable parameter (`mut node ?&Node`) and writes the subtree root into it, so the recursion `llrb_insert(mut node.left, value)` updates the parent's field without copying the node. `flip_color` (line 266) and `blacken` (line 272) work the same way on a link, and rotations rebuild the two nodes because the alternative (rewiring pointers on immutable nodes) is what V rejects.
- `Node` is marked `@[heap]` (line 3) because it is created with `&Node{...}`: without the attribute V would warn about returning the address of a local variable. Memory is managed by V's default collector; the module frees nothing by hand.
- The heap is flat and uses index arithmetic on the slice itself; `sift_down` (line 171) validates `n > arr.len`, `root < 0`, and `root >= n` before touching anything and uses `half = n / 2` to guarantee that the left child exists.
- Recursion: V does not guarantee TCO. Quick bounds the stack to $O(\log n)$ by iterating the larger partition; merge and the tree are recursive with $O(\log n)$ depth; `append_in_order` (line 318) walks the tree in depth and appends with `<<` ($O(1)$ amortised).
- Suite conventions: `v test` discovers `tests/*_test.v` and runs the `test_*` functions; wrappers `quick_variant` (:28), `heap_variant` (:33), `merge_variant` (:38), and `rb_variant` (:42) adapt the `mut []int` signature to `?[]int` so a single assertion function can walk the case table. Data identity is checked with `voidptr(result.data) == voidptr(input.data)` only when the input is not empty: in V every empty slice has `data == 0`, so two different empty slices compare equal.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado para cada algoritmo. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for each algorithm.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, de la representación o de la ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y su coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and its actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) |
| Guía por familias / Family guide | [`implementations/08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/implementations/08_Efficient_Sort/) |
| Primera base del lenguaje / First language reference | [`data_structures_basics`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | [`numbers`](../../foundations/numbers/) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](https://yorche3.github.io/programming_languages/core/00_Project_Initialization_Guide/) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](https://yorche3.github.io/programming_languages/docs/AGENT_Template/) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](https://yorche3.github.io/programming_languages/docs/WORKFLOW/) |
| Documentación oficial del lenguaje / Language official docs | [V language documentation](https://github.com/vlang/v/blob/master/doc/docs.md) |

---

*[← Volver a Algoritmos Puros](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
