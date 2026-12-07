% devuelve 1 si son iguales o 0 si no
coincide(X, X, 1).
coincide(X, Y, 0) :-
    X \= Y.

% dos mostros distintos que comparten solo una caracteristica
compatibles(A, B) :-
    mostro(A, NivelA, AtribA, PoderA),
    mostro(B, NivelB, AtribB, PoderB),
    A \= B,
    coincide(NivelA, NivelB, C1),
    coincide(AtribA, AtribB, C2),
    coincide(PoderA, PoderB, C3),
    Total is C1 + C2 + C3,
    Total =:= 1.

esta_en_mazo(Nombre) :-
    en_mazo(Nombre, Copias),
    integer(Copias),
    Copias > 0.

% jugada valida de mundo chiquito
terna(M, P, B) :-
    en_mano(M),
    esta_en_mazo(P),
    compatibles(M, P),
    esta_en_mazo(B),
    compatibles(P, B).

imprimir_ternas([]).
imprimir_ternas([terna(M, P, B) | Resto]) :-
    write(M),
    write(' '),
    write(P),
    write(' '),
    write(B),
    nl,
    imprimir_ternas(Resto).

% imprime todas las ternas sin repetidos y ordenadas
mundo_chiquito :-
    findall(terna(M, P, B), terna(M, P, B), Todas),
    sort(Todas, SinRepetidos),
    imprimir_ternas(SinRepetidos).

puentes(M, B, Ps) :-
    findall(P, (esta_en_mazo(P), compatibles(M, P), compatibles(P, B)), Lista),
    sort(Lista, Ps).
