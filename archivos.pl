limpiar_mazo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

es_hecho_mazo(mostro(_, _, _, _)).
es_hecho_mazo(conjuro(_)).
es_hecho_mazo(en_mazo(_, _)).
es_hecho_mazo(en_mano(_)).

leer_hechos(Flujo) :-
    read(Flujo, Termino),
    procesar_termino(Termino, Flujo).

procesar_termino(end_of_file, _) :-
    % corte verde, detiene la lectura al final del archivo y evita seguir probando
    !.
procesar_termino(Termino, Flujo) :-
    es_hecho_mazo(Termino),
    assertz(Termino),
    leer_hechos(Flujo).

cargar_mazo(Archivo) :-
    limpiar_mazo,
    open(Archivo, read, Flujo, [encoding(utf8)]),
    leer_hechos(Flujo),
    close(Flujo).

escribir_hechos(_, []).
escribir_hechos(Flujo, [Hecho | Resto]) :-
    writeq(Flujo, Hecho),
    write(Flujo, '.'),
    nl(Flujo),
    escribir_hechos(Flujo, Resto).

% guarda los hechos para poder volver a cargarlos igual
guardar_mazo(Archivo) :-
    open(Archivo, write, Flujo, [encoding(utf8)]),
    findall(mostro(N1, Niv, Atr, Pod), mostro(N1, Niv, Atr, Pod), Mostros),
    findall(conjuro(N2), conjuro(N2), Conjuros),
    findall(en_mazo(N3, Cop), en_mazo(N3, Cop), Mazo),
    findall(en_mano(N4), en_mano(N4), Mano),
    escribir_hechos(Flujo, Mostros),
    escribir_hechos(Flujo, Conjuros),
    escribir_hechos(Flujo, Mazo),
    escribir_hechos(Flujo, Mano),
    close(Flujo).
