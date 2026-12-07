atributo_permitido(agua).
atributo_permitido(fuego).
atributo_permitido(viento).
atributo_permitido(tierra).
atributo_permitido(luz).
atributo_permitido(oscuridad).
atributo_permitido(divino).

en_catalogo(Nombre) :-
    mostro(Nombre, _, _, _).
en_catalogo(Nombre) :-
    conjuro(Nombre).

% reglas para cada error del mazo
error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ (integer(Copias), Copias >= 1, Copias =< 3).

error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(Copias, en_mazo(Nombre, Copias), Lista),
    length(Lista, Cantidad),
    Cantidad >= 2.

error_mazo(desconocida(Nombre)) :-
    en_mazo(Nombre, _),
    \+ en_catalogo(Nombre).

error_mazo(desconocida(Nombre)) :-
    en_mano(Nombre),
    \+ en_catalogo(Nombre).

error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre).

error_mazo(duplicada(Nombre)) :-
    en_catalogo(Nombre),
    findall(Nombre, en_catalogo(Nombre), Lista),
    length(Lista, Cantidad),
    Cantidad >= 2.

error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ (integer(Nivel), Nivel >= 1, Nivel =< 12).

error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ (integer(Poder), Poder >= 0, 0 =:= Poder mod 50).

error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ atributo_permitido(Atributo).

errores_mazo(Es) :-
    findall(Error, error_mazo(Error), Lista),
    sort(Lista, Es).

mazo_valido :-
    errores_mazo([]).
