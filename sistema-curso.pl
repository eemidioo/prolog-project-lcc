% sistema-curso.pl

:- ensure_loaded('src/areas').
:- ensure_loaded('src/usuarios').
:- ensure_loaded('src/regras').
:- ensure_loaded('src/cursos').
	
main :-	
	% mostrar_cursos(gabriel),
	% mostrar_cursos(ana),
	% mostrar_cursos(emidio),
	writeln("------ Sistema de recomendação de curso ------"),
	cadastrar_usuario(Usuario),
	mostrar_cursos(Usuario).
	
:- initialization(main).