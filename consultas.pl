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

% parte de la dcg (pendiente)
leer_consulta(_, _) :-
    fail.
