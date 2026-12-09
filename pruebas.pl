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
     [setup(assertz(user:mostro(aislado_test, 11, divino, 9950))),
      cleanup(retract(user:mostro(aislado_test, 11, divino, 9950))),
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

% pruebas de nucleo, validacion, archivos y mazo propio

:- begin_tests(nucleo_validacion_pruebas).

test(compatibles_basico, [setup(cargar_mazo('mazos/mitakihara.pl')), nondet]) :-
    compatibles(madoka, mami),
    \+ compatibles(madoka, madoka),
    \+ compatibles(madoka, homura),
    \+ compatibles(homura, elsa_maria).

test(terna_sin_copia_en_mazo, [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    \+ terna(madoka, _, madoka).

test(terna_con_copia_en_mazo, [setup(cargar_mazo('mazos/mitakihara.pl')), nondet]) :-
    terna(kyubey, mami, kyubey).

test(terna_excluye_conjuros, [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    \+ terna(mundo_chiquito, _, _),
    \+ terna(_, mundo_chiquito, _),
    \+ terna(_, _, mundo_chiquito),
    \+ terna(_, _, contrato).

test(puentes_ordenados_y_vacio, [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    puentes(madoka, homura, Ps1),
    Ps1 == [mami],
    puentes(kyubey, walpurgis, Ps2),
    Ps2 == [].

test(mundo_chiquito_orden_y_sin_duplicados, [cleanup(limpiar_mazo)]) :-
    limpiar_mazo,
    assertz(user:mostro(uno, 5, luz, 2100)),
    assertz(user:mostro(dos, 7, luz, 2400)),
    assertz(user:mostro(tres, 7, viento, 2500)),
    assertz(user:en_mazo(uno, 1)),
    assertz(user:en_mazo(dos, 1)),
    assertz(user:en_mazo(tres, 1)),
    assertz(user:en_mano(uno)),
    assertz(user:en_mano(uno)),
    assertz(user:en_mano(dos)),
    assertz(user:en_mano(tres)),
    with_output_to(string(Salida), mundo_chiquito),
    Salida == "dos tres dos\ndos uno dos\ntres dos tres\ntres dos uno\nuno dos tres\nuno dos uno\n".

test(validacion_mazo_valido, [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    mazo_valido,
    errores_mazo(Es),
    Es == [].

test(validacion_nueve_errores, [setup(cargar_mazo('mazos/invalido_validacion.pl'))]) :-
    \+ mazo_valido,
    errores_mazo(Es),
    sort([
        copias_invalidas(kyubey, 4),
        copias_invalidas(homura, 0),
        desconocida(sayaka),
        repetida_en_mazo(mami),
        duplicada(madoka),
        nivel_invalido(walpurgis, 13),
        poder_invalido(kyubey, 75),
        atributo_invalido(homura, tiempo),
        mano_no_mostro(contrato)
    ], Esperados),
    Es == Esperados.

test(guardar_y_cargar_ida_y_vuelta, [setup(cargar_mazo('mazos/mitakihara.pl'))]) :-
    findall(mostro(N1, Niv, Atr, Pod), mostro(N1, Niv, Atr, Pod), MostrosAntes),
    findall(conjuro(N2), conjuro(N2), ConjurosAntes),
    findall(en_mazo(N3, Cop), en_mazo(N3, Cop), MazoAntes),
    findall(en_mano(N4), en_mano(N4), ManoAntes),
    ArchivoTmp = 'tmp_ida_vuelta.pl',
    guardar_mazo(ArchivoTmp),
    limpiar_mazo,
    cargar_mazo(ArchivoTmp),
    findall(mostro(N5, Niv2, Atr2, Pod2), mostro(N5, Niv2, Atr2, Pod2), MostrosDespues),
    findall(conjuro(N6), conjuro(N6), ConjurosDespues),
    findall(en_mazo(N7, Cop2), en_mazo(N7, Cop2), MazoDespues),
    findall(en_mano(N8), en_mano(N8), ManoDespues),
    delete_file(ArchivoTmp),
    MostrosAntes == MostrosDespues,
    ConjurosAntes == ConjurosDespues,
    MazoAntes == MazoDespues,
    ManoAntes == ManoDespues.

test(mazo_propio_olimpo, [setup(cargar_mazo('mazos/olimpo.pl'))]) :-
    mazo_valido,
    findall(terna(M, P, B), terna(M, P, B), Todas),
    sort(Todas, Unicas),
    length(Unicas, Cantidad),
    Cantidad >= 6,
    Cantidad == 9,
    \+ terna(atenea, _, atenea),
    once(terna(apolo, artemisa, apolo)).

:- end_tests(nucleo_validacion_pruebas).
