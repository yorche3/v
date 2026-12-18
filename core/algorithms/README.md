# 🚀 Algoritmos Puros / Algorithms Pure — V

Implementaciones de la [Fase 1 — Algoritmos Puros](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **V**: ordenamientos elementales, estructuras de datos propias, ordenamientos óptimos y distribuidos, y búsqueda.

Los módulos de esta fase trabajan sobre **arrays de valor** (`[]int`): reciben el array por valor, ordenan una copia local y devuelven el array ordenado. `[]int` no admite `null`, así que el caso nulo no es representable en la firma; `efficient_sort` sí distingue la entrada ausente de la vacía con `?[]int` y `none`.

---

## 📂 Módulos / Modules

| Módulo | Especificación | Enfoque | Tests | Estado |
|--------|---------------|---------|:-----:|:------:|
| [`naive_sort/`](naive_sort/) | [05_Naive_Sort](https://yorche3.github.io/programming_languages/core/algorithms/05_Naive_Sort/) | `v test .` (framework integrado) | 21 | ✅ |
| [`data_structures_basics/`](data_structures_basics/) | [06_Data_Structures_Basics](https://yorche3.github.io/programming_languages/core/algorithms/06_Data_Structures_Basics/) | `v test .` (framework integrado) | 15 | ✅ |
| [`data_structures_advanced/`](data_structures_advanced/) | [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) | `v test .` (framework integrado) | 23 | ✅ |
| [`efficient_sort/`](efficient_sort/) | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) | `v test .` (framework integrado) | 8 | ✅ |

---

## 📁 Estructura / Structure

```text
algorithms/
├── naive_sort/                  # 05_Naive_Sort
│   ├── v.mod                    # Manifiesto del módulo: name 'naive_sort'
│   ├── .gitignore               # Ejecutable compilado y artefactos nativos
│   ├── src/
│   │   └── naive_sort.v         # module src: 3 funciones públicas
│   ├── test/
│   │   └── naive_sort_test.v    # 3 funciones test_* × 7 casos
│   └── README.md
├── data_structures_basics/      # 06_Data_Structures_Basics
│   ├── v.mod                    # Manifiesto del módulo: name 'data_structures_basics'
│   ├── .editorconfig            # Configuración de formato y estilo
│   ├── .gitignore               # Artefactos nativos y ejecutables
│   ├── src/
│   │   └── data_structures_basics.v # module src: Node, LinkedList, Stack, Queue
│   ├── tests/
│   │   └── data_structures_basics_test.v # 23 funciones test_*
│   └── README.md
├── data_structures_advanced/    # 07_Data_Structures_Advanced
│   ├── v.mod                    # Manifiesto del módulo: name 'data_structures_advanced'
│   ├── .editorconfig            # Configuración de formato y estilo
│   ├── .gitattributes           # Atributos de control de versiones git
│   ├── .gitignore               # Artefactos nativos y ejecutables
│   ├── src/
│   │   └── data_structures_advanced.v # module src: TreeNode, BinaryTree, GraphNode, Graph
│   ├── tests/
│   │   └── data_structures_advanced_test.v # 23 funciones test_*
│   └── README.md
└── efficient_sort/              # 08_Efficient_Sort
    ├── v.mod                    # Manifiesto del módulo: name 'efficient_sort'
    ├── .editorconfig            # Configuración de formato y estilo
    ├── .gitattributes           # Atributos de control de versiones git
    ├── .gitignore               # Artefactos nativos y ejecutables
    ├── src/
    │   └── efficient_sort.v     # module src: quick, merge, heap y árbol rojo-negro
    ├── tests/
    │   └── efficient_sort_test.v # 8 funciones test_*
    └── README.md
```

---

## 🛠️ Patrón común / Common Pattern

| Característica | Descripción |
|---------------|-------------|
| **Runtime** | V 0.5.2, instalado en `$HOME/.local/share/vlang` y cargado desde `.bashrc` |
| **CLI** | `v test .`, ejecutado desde la raíz del módulo |
| **Andamiaje** | ✍️ Estructura manual (`mkdir -p src test` + `v.mod`), la que ya usa [`foundations/numbers/`](../foundations/numbers/); `efficient_sort` se creó con `v init --lib` |
| **Framework de tests** | El integrado de V: archivos `_test.v`, funciones `test_*` y `assert` |
| **Runner** | `v test .` descubre los `_test.v`; no hay `run_tests.v` |
| **Separación** | `src/` (módulo `src`) ↔ `tests/` (suites); `naive_sort` conserva `test/`, como declara su README |
| **Módulo fuente** | Un archivo `src/<modulo>.v` con `module src` y funciones `pub fn`, como `numbers.v` |
| **API** | Una función por algoritmo: `src.selection_sort(arr)`, etc. |
| **Naming** | `snake_case` idéntico al de la especificación (`selection_sort`), como en los otros módulos V del repositorio |
| **Semántica de valor** | Los arrays son valores: `naive_sort` ordena una copia mutable `result` (`arr.clone()`) y devuelve el array ordenado; `efficient_sort` ordena **in situ** con quick/heap y devuelve un slice nuevo con merge/árbol |
| **Nulabilidad** | `[]int` no admite `null`: `naive_sort`, `data_structures_basics` y `data_structures_advanced` no representan el caso nulo; `efficient_sort` sí separa la entrada ausente de la vacía con `?[]int` y `none` |
| **Mensajes de aserción** | `assert cond, 'mensaje'`: V **sí** admite mensaje, con el formato `"{algorithm} should sort {caso}"` |
| **Verificación estática** | La propia compilación de `v test .`, sin warnings ni errores |
| **Artefactos** | Ejecutables de módulo (`naive_sort`, `efficient_sort`, sus variantes `.exe`) y objetos nativos (`*.out`, `*.o`, `*.so`, `*.dylib`, `*.dll`) — ignorados por el `.gitignore` |
| **Particularidades** | El parámetro no puede redeclararse con `:=` (`error: redefinition of 'array'`): parámetro `arr` y copia `result`; rangos semiabiertos `0 .. n - 1`; intercambio con asignación doble `a, b = b, a`; constantes vacías con tipo explícito (`[]int{}`) |

---

## 🚀 Compilación rápida / Quick Build

```bash
# Naive Sort Tests
cd naive_sort
v test .

# Data Structures Basics Tests
cd ../data_structures_basics
v test .

# Data Structures Advanced Tests
cd ../data_structures_advanced
v test .

# Efficient Sort Tests
cd ../efficient_sort
v test .
```

---

## ▶️ Siguiente / Next

👉 Continúa con los módulos pendientes de esta fase en el [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

👉 Continue with the pending modules of this phase in the [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
