# Decisiones de Arquitectura

## Samuel Sanabria (20-10591)

### D3. Diseño de la DCG de consultas, precedencia de operadores y recursión por la izquierda

**Contexto:**  
El predicado `leer_consulta/2` en `consultas.pl` debe reconocer consultas en español mediante una DCG escrita a mano (sin `dcg/basics`, `dcg/high_order`, `term_to_atom` ni expresiones regulares) y construir condiciones usando los operadores `no` (`900, fy`), `y` (`950, xfy`) y `o` (`960, xfy`). Si se escribe una gramática plana como `cond(A o B) --> cond(A), [o], cond(B)`, Prolog entra en recursión por la izquierda infinita porque se llama a `cond` sin haber consumido ningún token, y además no respeta que `no` liga más fuerte que `y`, y `y` más fuerte que `o`.

**Opciones:**  
1. Reconocer directamente sobre códigos de caracteres y resolver la precedencia en una segunda pasada sobre una lista plana de tokens. Esto complica mucho el manejo de espacios, mayúsculas y tildes, y duplica la lógica de análisis.
2. Normalizar y tokenizar primero con `string_lower/2`, `split_string/4`, `number_string/2` y `atom_string/2` (`tokenizar_consulta/2`), y estratificar la DCG en cuatro niveles sin recursión por la izquierda (`cond_o`, `cond_y`, `cond_no`, `cond_simple`) donde cada nivel delega el lado izquierdo al nivel de mayor precedencia y recursa por la derecha en el mismo nivel.

**Decisión:**  
Elegimos la segunda opción en `consultas.pl`: tokenizar primero a átomos y números (conservando un único corte rojo en `palabra_a_token/2` para no duplicar números como átomos) y estructurar la DCG en capas `cond_o` -> `cond_y` -> `cond_no` -> `cond_simple`, validando además las palabras reservadas y tipos en `valor_dcg/4`.

**Consecuencias:**  
Con esta estratificación evitamos completamente la recursión por la izquierda (la DCG siempre consume al menos un token antes de volver a llamarse), respetamos exactamente la precedencia y asociatividad a la derecha `xfy` de `no`, `y`, `o` (como en `nivel = 1 o (nivel = 2 y atributo = luz)`), e ignoramos de forma natural mayúsculas, espacios extra y la tilde en `cuántas`/`cuantas`. Perdimos el soporte de paréntesis en las consultas en español (que el enunciado tampoco exige) y tuvimos que envolver la llamada en `once/1` dentro de `leer_consulta/2` para no dejar puntos de elección abiertos en `plunit`. Si más adelante quisiéramos soportar paréntesis, bastaría agregar una regla en `cond_no` que reconozca `'('`, `cond_o(C)`, `')'`.

---

### D4. Representación de la frontera en la búsqueda en anchura (`cadena_minima/3`)

**Contexto:**  
En `busqueda.pl`, `cadena_minima(X, Y, Cadena)` debe encontrar el camino más corto entre dos mostros del catálogo usando `compatibles/2`. Como la relación `compatibles/2` es simétrica, el grafo siempre tiene ciclos de longitud 2 y más largos; una búsqueda en profundidad podría dar caminos más largos que el mínimo o ciclarse, y una búsqueda en anchura que solo evite repetir nodos dentro de cada camino crecería exponencialmente en grafos densos.

**Opciones:**  
1. Guardar en la cola caminos sin lista global de visitados, revisando solo `\+ member(Sig, CaminoActual)`. Aunque termina, vuelve a expandir el mismo mostro por múltiples rutas y puede tardar mucho si no hay camino.
2. Representar la frontera como una cola FIFO de caminos invertidos `[Actual | Anteriores]` junto con una lista global `Visitados` de mostros ya encolados (`bfs/4`), marcando cada vecino nuevo al encolarlo (`append(Visitados, Vecinos, Visitados2)`) y colocando un corte rojo al encontrar `Destino` en la cabeza de la cola.

**Decisión:**  
Elegimos la segunda opción en `busqueda.pl`: cola de caminos invertidos con lista global `Visitados`, deduplicando vecinos con `sort/2` y usando `once(mostro/4)` al inicio y un corte rojo en el caso base de `bfs/4`.

**Consecuencias:**  
Ganamos que cada mostro del catálogo se encola como máximo una vez, por lo que la búsqueda termina siempre incluso cuando no existe camino (por ejemplo con un mostro aislado), y el primer camino en llegar a `Destino` es garantizadamente de longitud mínima; además el corte rojo evita que el backtracking siga devolviendo caminos más largos. Perdimos la posibilidad de enumerar todos los caminos empatados con la misma longitud mínima (solo se devuelve el primero en orden lexicográfico de vecinos) y el uso de `append/3` sobre la cola tiene costo lineal respecto al tamaño de la frontera, lo cual es despreciable para el tamaño de un mazo pero en grafos muy grandes se mejoraría usando listas de diferencia.
