# Declaración de Uso de IA

**Herramientas utilizadas y propósito:**  
Se utilizó un asistente de IA integrado en el editor (Antigravity) como apoyo para diseñar la búsqueda en anchura en `busqueda.pl`, estructurar la evaluación de condiciones y la DCG de consultas en `consultas.pl`, escribir casos de prueba en `pruebas.pl` y revisar la redacción de `DECISIONES.md`.

**Ejemplos concretos de sugerencias corregidas:**  
1. **Puntos de elección innecesarios en `leer_consulta/2`:** Al agregar la comprobación `(string(Texto) ; atom(Texto))` en `consultas.pl`, al correr `pruebas_proyecto2.pl` aparecieron advertencias de *choicepoint* en las cuatro pruebas de `leer_consulta/2` porque la disyunción `;` dejaba una alternativa abierta. Se corrigió envolviendo la comprobación en `once((string(Texto) ; atom(Texto)))` para mantener el predicado determinista sin cortes adicionales.
2. **Comparaciones numéricas sobre atributos no numéricos:** En una versión preliminar de `cumple_condicion/2`, operadores como `>` o `<` se evaluaban directamente sobre los valores extraídos del mostro, lo que lanzaba un `type_error` ante consultas como `cartas(atributo > luz, L)`. Se corrigió verificando `number(V), number(Val)` antes de comparar y restringiendo los tipos esperados por característica en `valor_dcg/4`.
