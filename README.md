# Proyecto 2 — Mundo Chiquito en Prolog

**Materia:** CI-3661 — Laboratorio de Lenguajes de Programación I (Sep–Dic 2026)  
**Integrantes:** Nadheska  y Samuel

Herramienta en SWI-Prolog 9 para duelistas de *Duelo de Mostros*: carga y guarda
mazos desde archivos `.pl`, valida reglas de construcción, calcula todas las jugadas
posibles del conjuro **Mundo Chiquito**, busca cadenas mínimas entre mostros y
traduce consultas en español mediante una DCG.

---

## División del trabajo en pareja

Para trabajar en paralelo sin pisarnos en Git, el proyecto se dividió en dos partes
equilibradas y modulares:

### Parte 1 — Nadheska
- `mundo_chiquito.pl`: punto de entrada, hechos dinámicos y carga de módulos.
- `nucleo.pl` (Sección 3.1): `compatibles/2`, `terna/3`, `mundo_chiquito/0`, `puentes/3`.
- `validacion.pl` (Sección 3.3): `errores_mazo/1`, `mazo_valido/0`.
- `archivos.pl` (Sección 3.4): `cargar_mazo/1`, `guardar_mazo/1`.
- `mazos/olimpo.pl`: mazo propio original válido (produce 9 ternas).
- `pruebas.pl`: pruebas `plunit` de núcleo, copias, validación, carga/guardado y mazo propio.
- `DECISIONES.md`: ADR 1 (ternas, duplicados y copias) y ADR 2 (validación, `findall` y negación segura).

### Parte 2 — Samuel
- `busqueda.pl` (Sección 3.2): `cadena_minima/3` con búsqueda en anchura (BFS).
- `consultas.pl` (Sección 3.5): operadores `op/3` (`no`, `y`, `o`), evaluación de condiciones `cartas/2` y DCG `leer_consulta/2`.
- `pruebas.pl`: agregar pruebas `plunit` de `cadena_minima/3`, `cartas/2` y precedencia de `leer_consulta/2`.
- `DECISIONES.md`: completar ADR 3 (DCG, precedencia y recursión por la izquierda) y ADRs opcionales si aplica.
- Verificación final con `pruebas_proyecto2.pl` y creación del tag `entrega`.

---

## Estructura del repositorio

```text
.
├── mundo_chiquito.pl      # Punto de entrada principal
├── nucleo.pl              # (Nadhe) compatibles/2, terna/3, mundo_chiquito/0, puentes/3
├── validacion.pl          # (Nadhe) errores_mazo/1, mazo_valido/0
├── archivos.pl            # (Nadhe) cargar_mazo/1, guardar_mazo/1
├── busqueda.pl            # (Samuel) cadena_minima/3 (BFS)
├── consultas.pl           # (Samuel) op/3, cartas/2, leer_consulta/2 (DCG)
├── pruebas.pl             # Pruebas unitarias con plunit
├── mazos/
│   ├── mitakihara.pl      # Mazo válido de ejemplo
│   ├── invalido_validacion.pl  # Mazo de ejemplo con 9 errores
│   └── olimpo.pl          # Mazo propio original (9 ternas)
├── DECISIONES.md          # Decisiones de diseño (ADR)
├── IA.md                  # Registro de uso de IA
└── README.md              # Este archivo
```

---

## Cómo ejecutar

Requiere **SWI-Prolog 9** (`swipl`).

### Uso interactivo
```bash
swipl -s mundo_chiquito.pl
```

Ejemplo dentro de SWI-Prolog:
```prolog
?- cargar_mazo('mazos/mitakihara.pl').
true.

?- mazo_valido.
true.

?- puentes(madoka, homura, Ps).
Ps = [mami].

?- mundo_chiquito.
```

### Ejecutar pruebas unitarias
```bash
swipl -g run_tests -t halt pruebas.pl
```

Y cuando tengan `pruebas_proyecto2.pl` en la raíz del repositorio:
```bash
swipl -g run_tests -t halt pruebas_proyecto2.pl
```
