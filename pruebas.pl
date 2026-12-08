:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

% pruebas de busqueda en anchura, evaluacion de condiciones y dcg de consultas

:- begin_tests(busqueda_pruebas, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

test(cadena_trivial_mismo_mostro) :-
    cadena_minima(madoka, madoka, C),
    C == [madoka].

test(cadena_minima_kyubey_walpurgis) :-
    cadena_minima(kyubey, walpurgis, C),
    C = [kyubey | _],
    last(C, walpurgis),
    length(C, 4).

test(cadena_minima_directa_y_puente) :-
    cadena_minima(madoka, homura, C),
    C == [madoka, mami, homura].

test(cadena_minima_sin_camino_falla,
     [setup(assertz(mostro(aislado_test, 11, divino, 9950))),
      cleanup(retract(mostro(aislado_test, 11, divino, 9950))),
      fail]) :-
    cadena_minima(madoka, aislado_test, _).

test(cadena_minima_conjuro_falla, fail) :-
    cadena_minima(madoka, contrato, _).

:- end_tests(busqueda_pruebas).

:- begin_tests(consultas_pruebas, [setup(cargar_mazo('mazos/mitakihara.pl'))]).

test(cartas_condicion_compuesta) :-
    cartas(nivel > 5 y no atributo = oscuridad, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].

test(cartas_disyuncion_y_rangos) :-
    cartas(nivel = 1 o nivel = 12, L1),
    L1 == [kyubey, walpurgis],
    cartas(poder >= 2500 y poder =< 4000, L2),
    L2 == [madoka, oktavia, walpurgis].

test(cartas_comparacion_sin_sentido) :-
    cartas(atributo > luz, L),
    L == [].

test(leer_cinco_tipos_consulta) :-
    leer_consulta("ternas con kyubey", Q1),
    Q1 == ternas(kyubey),
    leer_consulta("puentes de madoka a homura", Q2),
    Q2 == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", Q3),
    Q3 == cadena(kyubey, walpurgis),
    leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q4),
    Q4 == cartas(nivel > 5 y no atributo = oscuridad),
    leer_consulta("cuántas cartas con atributo luz o atributo agua", Q5),
    Q5 == cuantas(atributo = luz o atributo = agua).

test(leer_mayusculas_tildes_y_espacios) :-
    leer_consulta("  CUANTAS   Cartas   con   NIVEL   menor   que   4  ", Q),
    Q == cuantas(nivel < 4).

test(leer_precedencia_no_y_o) :-
    leer_consulta("cartas con nivel 1 o nivel 2 y atributo luz", Q1),
    Q1 == cartas(nivel = 1 o (nivel = 2 y atributo = luz)),
    leer_consulta("cartas con no nivel 1 y atributo luz o poder mayor que 3000", Q2),
    Q2 == cartas((no (nivel = 1) y atributo = luz) o poder > 3000).

test(leer_consultas_invalidas_fallan, fail) :-
    leer_consulta("dame todas las cartas", _).

test(leer_palabra_reservada_como_valor_falla, fail) :-
    leer_consulta("cartas con nivel mayor", _).

test(leer_valor_tipo_invalido_falla, fail) :-
    leer_consulta("cartas con nivel luz", _).

:- end_tests(consultas_pruebas).
