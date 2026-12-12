# Decisiones de Arquitectura

## Nadheska García (19-10054)

### D1. Unicidad, orden y manejo de copias en `terna/3` y `mundo_chiquito/0`

**Contexto:**  
El predicado `mundo_chiquito/0` en `nucleo.pl` debe imprimir todas las jugadas válidas `(M, P, B)` una por línea, sin repetidos y en orden lexicográfico, respetando la regla de copias: `B` solo puede tener el mismo nombre que `M` si esa carta también está en el mazo (`en_mazo/2` con al menos una copia), y ningún conjuro puede entrar en una terna. Si solo se imprimieran soluciones con un ciclo de fallo (`terna(M, P, B), write(...), fail`), aparecerían duplicados cada vez que haya hechos repetidos en `en_mano/1` o `en_mazo/2`, entradas duplicadas en el catálogo o cláusulas solapadas en `compatibles/2`, y además saldrían en el orden de carga de los hechos en vez de orden lexicográfico.

**Opciones:**  
1. Usar `setof/3` para obtener las ternas ordenadas y sin repetidos. El problema es que `setof/3` falla cuando no existe ninguna terna válida, obligando a agregar una rama extra para el caso vacío.
2. Recolectar las soluciones con `findall/3`, ordenar y eliminar duplicados en un solo paso con `sort/2`, e imprimir la lista resultante recursivamente con `imprimir_ternas/1`.

**Decisión:**  
Elegimos la segunda opción en `nucleo.pl`. Para `compatibles/2` usamos el auxiliar `coincide/3` que suma `1` por cada característica igual y exige `Total =:= 1` junto con `A \= B`, consultando `mostro/4` para ambos lados (lo que excluye conjuros automáticamente). En `terna/3` verificamos `en_mano(M)`, `esta_en_mazo(P)` y `esta_en_mazo(B)` (con copias enteras mayores a 0), garantizando que `B = M` solo se acepte cuando `M` también tiene copias en el mazo.

**Consecuencias:**  
`mundo_chiquito/0` siempre tiene éxito aunque no haya ternas, nunca imprime duplicados y mantiene el orden lexicográfico exacto sin necesidad de cortes en `nucleo.pl`. Como desventaja se guarda la lista completa de ternas en memoria antes de imprimir, lo cual no afecta el rendimiento para mazos normales.

---

### D2. Recolección de errores en `errores_mazo/1`, `findall/3` y negación segura

**Contexto:**  
En `validacion.pl`, `errores_mazo(Es)` debe devolver la lista ordenada (con `sort/2`) de todos los errores del catálogo, el mazo y la mano actuales, y `mazo_valido/0` debe tener éxito únicamente cuando esa lista está vacía.

**Opciones:**  
1. Validar cada categoría en predicados separados y unir los resultados con varios `findall/3` y `append/3`, lo que alarga el código y dificulta agregar nuevas reglas.
2. Definir un predicado `error_mazo/1` con una cláusula declarativa por cada tipo de error, recolectar todas las soluciones con un solo `findall(Error, error_mazo(Error), Lista)` y depurar duplicados y orden con `sort/2`.

**Decisión:**  
Elegimos la segunda opción en `validacion.pl`. Cada regla de `error_mazo/1` primero instancia las variables a partir de los hechos (`en_mazo/2`, `en_mano/1`, `mostro/4` o `en_catalogo/1`) y recién después aplica la negación `\+` (por ejemplo `en_mazo(Nombre, _), \+ en_catalogo(Nombre)` o `mostro(Nombre, _, Atributo, _), \+ atributo_permitido(Atributo)`).

**Consecuencias:**  
El código queda modular y sin cortes, y `sort/2` elimina automáticamente los repetidos que producen reglas como `repetida_en_mazo/1` o `duplicada/1`. Además se evita la negación insegura: si se llamara `\+ en_catalogo(Nombre)` antes de instanciar `Nombre`, Prolog evaluaría si existe alguna carta en el catálogo y fallaría siempre mientras el catálogo no esté vacío, sin reportar nunca cartas desconocidas.

---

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
