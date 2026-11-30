% regras.pl.

:- consult('usuarios').

recomendar(Usuario, Curso) :-
	interesse(Usuario, Area),
	curso_area(Curso, Area).
	
cursos_recomendados(Usuario, Cursos) :-
	setof(Curso, recomendar(Usuario, Curso), Cursos).
	
num_cursos_recomendados(Usuario, Curso, N) :-
	setof(Area, (interesse(Usuario, Area), curso_area(Curso, Area)), Areas),
	length(Areas, N).
	
% Mostra os cursos recomendados de um usuário.
mostrar_cursos(Usuario) :-
    format("Usuário ~w:~n", [Usuario]),
    (   cursos_recomendados(Usuario, Ids) ->  
		forall(member(Id, Ids),  (curso(Id, Nome), format("  - ~w~n", [Nome]) ));   
		writeln("  nenhum curso encontrado")
    ).
	
	
% Lê uma linha do teclado, já em minúsculas e sem espaços sobrando.
ler_linha(Prompt, Linha) :-
    format("~w", [Prompt]), flush_output,
    read_line_to_string(user_input, Bruto),
    string_lower(Bruto, Minusculo),
    normalize_space(string(Linha), Minusculo).

registrar_interesse(_, "") :- !.

registrar_interesse(Usuario, Texto) :-
    atom_string(Area, Texto),
    (   \+ area(Area)->  format("  Área '~w' não existe, ignorada.~n", [Area]) ;   interesse(Usuario, Area)   ->  
		true ;   assertz(interesse(Usuario, Area))
    ).

% Cadastra um usuário e seus interesses. Devolve o nome em Nome.
cadastrar_usuario(Nome) :-
    ler_linha("Nome do usuário: ", Str),
    Str \== "",
    atom_string(Nome, Str),
    (usuario(Nome) -> true ; assertz(usuario(Nome))),
    writeln("Áreas disponíveis:"),
	
    forall(area(A), format("  - ~w~n", [A])),
    ler_linha("Digite suas áreas, separadas por vírgula: ", Linha),
	
    split_string(Linha, ",", " ", Partes),
    forall(member(P, Partes), registrar_interesse(Nome, P)).

