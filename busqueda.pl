% busqueda de cadena minima entre mostros usando busqueda en anchura (bfs)

% camino mas corto de X a Y donde cada par consecutivo es compatible
cadena_minima(X, Y, Cadena) :-
    once(mostro(X, _, _, _)),
    once(mostro(Y, _, _, _)),
    bfs([[X]], Y, [X], Inv),
    reverse(Inv, Cadena).

% si la cabeza del primer camino en la cola es el destino, se encontro un camino minimo
bfs([[Destino | Resto] | _], Destino, _, [Destino | Resto]) :-
    % corte rojo: detiene el bfs al encontrar la primera solucion para no devolver caminos mas largos por backtracking
    !.

% expande el primer camino de la cola agregando vecinos compatibles no visitados al final
bfs([[Actual | Resto] | Cola], Destino, Visitados, Sol) :-
    findall(Sig,
            ( compatibles(Actual, Sig),
              \+ member(Sig, Visitados) ),
            Vecinos0),
    sort(Vecinos0, Vecinos),
    extender_caminos(Vecinos, [Actual | Resto], Nuevos),
    append(Visitados, Vecinos, Visitados2),
    append(Cola, Nuevos, Cola2),
    bfs(Cola2, Destino, Visitados2, Sol).

% construye los nuevos caminos agregando cada vecino al frente del camino actual invertido
extender_caminos([], _, []).
extender_caminos([V | Vs], Camino, [[V | Camino] | Resto]) :-
    extender_caminos(Vs, Camino, Resto).
