% regras.pl.
%
% Regras de recomendacao de cursos. A recomendacao combina dois aspectos:
%   1. os interesses do usuario (interesse/2 x curso_area/2);
%   2. os conhecimentos previos do usuario (conhecimento_previo/2 x requisito/2).

:- ensure_loaded('usuarios').
:- ensure_loaded('cursos').

% ---------------------------------------------------------------------------
% Regras de inferencia
% ---------------------------------------------------------------------------

% afinidade(Usuario, Curso, N): quantas areas de interesse do usuario o curso cobre.
afinidade(Usuario, Curso, N) :-
    curso(Curso, _),
    findall(Area, (interesse(Usuario, Area), curso_area(Curso, Area)), Areas),
    length(Areas, N).

% atende_requisitos(Usuario, Curso): o usuario possui todos os conhecimentos
% previos exigidos pelo curso.
atende_requisitos(Usuario, Curso) :-
    curso(Curso, _),
    forall(requisito(Curso, Area), conhecimento_previo(Usuario, Area)).

% lacunas(Usuario, Curso, Lacunas): conhecimentos previos que faltam ao usuario
% para o curso. Retorna [] quando nao falta nada.
lacunas(Usuario, Curso, Lacunas) :-
    curso(Curso, _),
    findall(Area,
            ( requisito(Curso, Area),
              \+ conhecimento_previo(Usuario, Area) ),
            Lacunas).

% recomendar(Usuario, Curso): recomendacao forte, com interesse e com todos os
% conhecimentos previos exigidos pelo curso.
recomendar(Usuario, Curso) :-
    afinidade(Usuario, Curso, N),
    N > 0,
    atende_requisitos(Usuario, Curso).

% recomendar_com_lacunas(Usuario, Curso): o usuario tem interesse no curso, mas
% ainda precisa adquirir algum conhecimento previo. Serve para sugerir o curso
% junto com o que deve ser estudado antes.
recomendar_com_lacunas(Usuario, Curso) :-
    afinidade(Usuario, Curso, N),
    N > 0,
    \+ atende_requisitos(Usuario, Curso).

% pontuacao(Usuario, Curso, Pontos): pontuacao da recomendacao.
% Cada area de interesse atendida vale 10 pontos e cada conhecimento previo
% exigido e ja dominado vale 5 pontos.
pontuacao(Usuario, Curso, Pontos) :-
    afinidade(Usuario, Curso, Afinidade),
    findall(Area, requisito(Curso, Area), Requisitos),
    length(Requisitos, TotalRequisitos),
    lacunas(Usuario, Curso, Faltando),
    length(Faltando, QtdFaltando),
    Atendidos is TotalRequisitos - QtdFaltando,
    Pontos is Afinidade * 10 + Atendidos * 5.

% melhores_cursos(Usuario, Cursos): cursos recomendados, do maior para o menor
% pontuacao.
melhores_cursos(Usuario, Cursos) :-
    findall(Pontos-Curso,
            ( recomendar(Usuario, Curso),
              pontuacao(Usuario, Curso, Pontos) ),
            Pares),
    sort(0, @>=, Pares, Ordenados),
    pairs_values(Ordenados, Cursos).

% ---------------------------------------------------------------------------
% Predicados de consulta
% ---------------------------------------------------------------------------

% cursos_recomendados(Usuario, Cursos): lista dos cursos recomendados.
cursos_recomendados(Usuario, Cursos) :-
    findall(Curso, recomendar(Usuario, Curso), Lista),
    sort(Lista, Cursos).

% num_cursos_recomendados(Usuario, Curso, N): quantidade de areas de interesse
% do usuario cobertas pelo curso. Retorna 0 quando nao ha nenhuma.
num_cursos_recomendados(Usuario, Curso, N) :-
    afinidade(Usuario, Curso, N).

% ---------------------------------------------------------------------------
% Interface com o usuario
% ---------------------------------------------------------------------------

% Mostra as recomendacoes de um usuario, com pontuacao e lacunas.
mostrar_cursos(Usuario) :-
    format("Usuario ~w:~n", [Usuario]),
    findall(Pontos-Curso,
            ( recomendar(Usuario, Curso),
              pontuacao(Usuario, Curso, Pontos) ),
            Pares),
    sort(0, @>=, Pares, Ordenados),
    (   Ordenados = [] ->
        writeln("  nenhum curso recomendado")
    ;   forall(member(Pontos-Curso, Ordenados),
               ( curso(Curso, Nome),
                 format("  - ~w (pontuacao ~w)~n", [Nome, Pontos]) ))
    ),
    findall(Curso-Lacunas,
            ( recomendar_com_lacunas(Usuario, Curso),
              lacunas(Usuario, Curso, Lacunas) ),
            Candidatos),
    sort(Candidatos, CandidatosOrdenados),
    (   CandidatosOrdenados = [] -> true
    ;   writeln("  Cursos de interesse que exigem conhecimentos previos:"),
        forall(member(Curso-Lacunas, CandidatosOrdenados),
               ( curso(Curso, Nome),
                 format("  - ~w (faltam: ~w)~n", [Nome, Lacunas]) ))
    ).

% Le uma linha do teclado, ja em minusculas e sem espacos sobrando.
ler_linha(Prompt, Linha) :-
    format("~w", [Prompt]), flush_output,
    read_line_to_string(user_input, Bruto),
    string_lower(Bruto, Minusculo),
    normalize_space(string(Linha), Minusculo).

% Registra uma area informada pelo usuario em uma das relacoes
% interesse/2 ou conhecimento_previo/2.
registrar_area(_, _, "") :- !.

registrar_area(Relacao, Usuario, Texto) :-
    atom_string(Area, Texto),
    Classe =.. [Relacao, Usuario, Area],
    (   \+ area(Area) ->
        format("  Area '~w' nao existe, ignorada.~n", [Area])
    ;   call(Classe) ->
        true
    ;   assertz(Classe)
    ).

registrar_interesse(Usuario, Texto) :-
    registrar_area(interesse, Usuario, Texto).

registrar_conhecimento(Usuario, Texto) :-
    registrar_area(conhecimento_previo, Usuario, Texto).

% Cadastra um usuario, seus interesses e seus conhecimentos previos.
% Devolve o nome em Nome.
cadastrar_usuario(Nome) :-
    ler_linha("Nome do usuario: ", Str),
    Str \== "",
    atom_string(Nome, Str),
    (   usuario(Nome) -> true ; assertz(usuario(Nome)) ),
    writeln("Areas disponiveis:"),
    forall(area(A), format("  - ~w~n", [A])),
    ler_linha("Digite suas areas de interesse, separadas por virgula: ", Interesses),
    split_string(Interesses, ",", " ", PartesInteresse),
    forall(member(P, PartesInteresse), registrar_interesse(Nome, P)),
    ler_linha("Digite suas areas de conhecimento previo, separadas por virgula: ", Conhecimentos),
    split_string(Conhecimentos, ",", " ", PartesConhecimento),
    forall(member(P, PartesConhecimento), registrar_conhecimento(Nome, P)).
