% usuarios.pl.

:- ensure_loaded('areas').
:- ensure_loaded('cursos').

:- dynamic usuario/1, interesse/2, conhecimento_previo/2.

% usuarios.
usuario(gabriel).
usuario(ana).
usuario(emidio).

% interesses de cada usuario.
interesse(gabriel, ingles).
interesse(gabriel, ciencias).

interesse(ana, artes).
interesse(ana, tecnologia).

interesse(emidio, medicina).

% conhecimentos previos de cada usuario.
% Representam as areas que o usuario ja domina antes de fazer um curso.
conhecimento_previo(gabriel, ingles).
conhecimento_previo(gabriel, matematica).
conhecimento_previo(gabriel, tecnologia).

conhecimento_previo(ana, artes).
conhecimento_previo(ana, tecnologia).

conhecimento_previo(emidio, artes).
conhecimento_previo(emidio, biologia).
conhecimento_previo(emidio, tecnologia).
