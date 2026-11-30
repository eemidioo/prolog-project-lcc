% usuarios.pl.

:- consult('areas').
:- consult('cursos').

:- dynamic usuario/1, interesse/2.

% usuarios
usuario(gabriel).
usuario(emidio).

%interesse(emidio, artes).
interesse(emidio, medicina).

interesse(gabriel, ingles).
interesse(gabriel, ciencias).