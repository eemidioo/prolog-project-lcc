% regras.pl

:- consult('usuario').
:- consult('cursos').

recomendar(Usuario, Curso) :-
	interesse(Usuario, Area),
	curso_area(Curso, Area).
	
cursos_recomendados(Usuario, Cursos) :-
	setof(Curso, recomendar(Usuario, Curso), Cursos).
	
num_cursos_recomendados(Usuario, Curso, N) :-
	setof(Area, (interesse(Usuario, Area), curso_area(Curso, Area)), Areas),
	length(Areas, N).
	