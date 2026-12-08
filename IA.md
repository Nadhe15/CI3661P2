# Declaración de Uso de IA

## Nadheska

**Herramientas utilizadas y propósito:**  
Se utilizó un asistente de IA en el editor como apoyo para estructurar los módulos del proyecto (`mundo_chiquito.pl`, `nucleo.pl`, `validacion.pl`, `archivos.pl`), redactar casos de prueba en `pruebas.pl`, diseñar el mazo propio `mazos/olimpo.pl` y revisar la redacción de `DECISIONES.md` y `README.md`.

**Ejemplos concretos de sugerencias revisadas y corregidas:**  
1. **Orden de términos en `errores_mazo/1` dentro de las pruebas:** Al escribir la prueba de los nueve errores de validación sobre `mazos/invalido_validacion.pl`, ordenar la lista esperada alfabéticamente a mano no coincide con `sort/2` porque Prolog ordena compuestos primero por aridad y luego por functor; se corrigió normalizando la lista esperada con `sort/2`.
2. **Guardado de nombres con acentos en `guardar_mazo/1`:** Usar `write/2` simple pierde comillas en átomos como `'semilla_de_aflicción'`; se cambió a `writeq/2` con `encoding(utf8)` para que `cargar_mazo/1` reconstruya exactamente la misma base de conocimiento.

---

## Samuel Sanabria

**Herramientas utilizadas y propósito:**  
Se utilizó un asistente de IA integrado en el editor (Antigravity) como apoyo para diseñar la búsqueda en anchura en `busqueda.pl`, estructurar la evaluación de condiciones y la DCG de consultas en `consultas.pl`, escribir casos de prueba en `pruebas.pl` y revisar la redacción de `DECISIONES.md`.

**Ejemplos concretos de sugerencias corregidas:**  
1. **Puntos de elección innecesarios en `leer_consulta/2`:** Al agregar la comprobación `(string(Texto) ; atom(Texto))` en `consultas.pl`, al correr `pruebas_proyecto2.pl` aparecieron advertencias de *choicepoint* en las cuatro pruebas de `leer_consulta/2` porque la disyunción `;` dejaba una alternativa abierta. Se corrigió envolviendo la comprobación en `once((string(Texto) ; atom(Texto)))` para mantener el predicado determinista sin cortes adicionales.
2. **Comparaciones numéricas sobre atributos no numéricos:** En una versión preliminar de `cumple_condicion/2`, operadores como `>` o `<` se evaluaban directamente sobre los valores extraídos del mostro, lo que lanzaba un `type_error` ante consultas como `cartas(atributo > luz, L)`. Se corrigió verificando `number(V), number(Val)` antes de comparar y restringiendo los tipos esperados por característica en `valor_dcg/4`.
