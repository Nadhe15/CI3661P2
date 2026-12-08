% operadores para condiciones
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% devuelve la lista ordenada y sin repetidos de los mostros del catalogo que cumplen Cond
cartas(Cond, L) :-
    findall(Nombre,
            ( mostro(Nombre, Nivel, Atrib, Poder),
              cumple_condicion(Cond, mostro(Nombre, Nivel, Atrib, Poder)) ),
            Lista),
    sort(Lista, L).

% extrae el valor de una caracteristica de un mostro
valor_caracteristica(nivel,    mostro(_, Nivel, _, _), Nivel).
valor_caracteristica(atributo, mostro(_, _, Atrib, _), Atrib).
valor_caracteristica(poder,    mostro(_, _, _, Poder), Poder).

% evalua si un mostro cumple una condicion simple o compuesta
cumple_condicion(no C, M) :-
    \+ cumple_condicion(C, M).
cumple_condicion(C1 y C2, M) :-
    cumple_condicion(C1, M),
    cumple_condicion(C2, M).
cumple_condicion(C1 o C2, M) :-
    ( cumple_condicion(C1, M)
    ; cumple_condicion(C2, M)
    ).
cumple_condicion(Car = Val, M) :-
    valor_caracteristica(Car, M, V),
    V == Val.
cumple_condicion(Car \= Val, M) :-
    valor_caracteristica(Car, M, V),
    V \== Val.
cumple_condicion(Car < Val, M) :-
    valor_caracteristica(Car, M, V),
    number(V),
    number(Val),
    V < Val.
cumple_condicion(Car > Val, M) :-
    valor_caracteristica(Car, M, V),
    number(V),
    number(Val),
    V > Val.
cumple_condicion(Car =< Val, M) :-
    valor_caracteristica(Car, M, V),
    number(V),
    number(Val),
    V =< Val.
cumple_condicion(Car >= Val, M) :-
    valor_caracteristica(Car, M, V),
    number(V),
    number(Val),
    V >= Val.

% reconoce una consulta en espanol mediante dcg y devuelve el termino correspondiente
leer_consulta(Texto, Consulta) :-
    once((string(Texto) ; atom(Texto))),
    tokenizar_consulta(Texto, Tokens),
    once(phrase(consulta_dcg(Consulta), Tokens)).

% convierte el texto a minusculas, separa palabras y transforma numeros y atomos
tokenizar_consulta(Texto, Tokens) :-
    string_lower(Texto, Bajo),
    split_string(Bajo, " \t\r\n", " \t\r\n", Palabras0),
    exclude(==(""), Palabras0, Palabras),
    maplist(palabra_a_token, Palabras, Tokens).

palabra_a_token(W, N) :-
    number_string(N, W),
    % corte rojo: si el token es numerico se evita generar tambien una version como atomo
    !.
palabra_a_token(W, A) :-
    atom_string(A, W).

% palabras reservadas de la gramatica que no deben aceptarse como nombres o valores sueltos
palabra_reservada(y).
palabra_reservada(o).
palabra_reservada(no).
palabra_reservada(mayor).
palabra_reservada(menor).
palabra_reservada(que).
palabra_reservada(con).
palabra_reservada(de).
palabra_reservada(a).

% gramatica dcg para los cinco formatos de consulta
consulta_dcg(ternas(M))     --> [ternas, con], nombre_dcg(M).
consulta_dcg(puentes(M, B)) --> [puentes, de], nombre_dcg(M), [a], nombre_dcg(B).
consulta_dcg(cadena(X, Y))  --> [cadena, de], nombre_dcg(X), [a], nombre_dcg(Y).
consulta_dcg(cartas(Cond))  --> [cartas, con], cond_o(Cond).
consulta_dcg(cuantas(Cond)) --> palabra_cuantas, [cartas, con], cond_o(Cond).

palabra_cuantas --> [cuantas].
palabra_cuantas --> ['cuántas'].

nombre_dcg(N) --> [N], { atom(N), \+ palabra_reservada(N) }.

% niveles de precedencia sin recursion por la izquierda: no > y > o
cond_o(C1 o C2) --> cond_y(C1), [o], cond_o(C2).
cond_o(C)       --> cond_y(C).

cond_y(C1 y C2) --> cond_no(C1), [y], cond_y(C2).
cond_y(C)       --> cond_no(C).

cond_no(no C)   --> [no], cond_no(C).
cond_no(C)      --> cond_simple(C).

cond_simple(Car > Val) --> caracteristica_dcg(Car), [mayor, que], valor_dcg(Car, Val).
cond_simple(Car < Val) --> caracteristica_dcg(Car), [menor, que], valor_dcg(Car, Val).
cond_simple(Car = Val) --> caracteristica_dcg(Car), valor_dcg(Car, Val).

caracteristica_dcg(nivel)    --> [nivel].
caracteristica_dcg(atributo) --> [atributo].
caracteristica_dcg(poder)    --> [poder].

% valida el tipo del valor segun la caracteristica para rechazar entradas mal formadas
valor_dcg(nivel, V)    --> [V], { integer(V) }.
valor_dcg(poder, V)    --> [V], { integer(V) }.
valor_dcg(atributo, V) --> [V], { atom(V), \+ palabra_reservada(V) }.
