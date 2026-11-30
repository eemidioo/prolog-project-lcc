% cursos.pl.

% areas do curso.
:- consult('areas').


% cursos.
% Inclua mais cursos aqui.
curso(cienc_comp, 	"Ciência da Computacao").
curso(desg_gr, 		"Design Gráfico").
curso(eng_amb, 		"Engenharia Ambiental").
curso(eng_cvl, 		"Engenharia Cívil").
curso(turismo, 		"Turismo").

curso_area(cienc_comp, matematica).
curso_area(cienc_comp, ciencias).
curso_area(cienc_comp, ingles).
curso_area(cienc_comp, tecnologia).

curso_area(desg_gr, tecnologia).
curso_area(desg_gr, ingles).
curso_area(desg_gr, artes).

curso_area(eng_amb, engenharia).
curso_area(eng_amb, biologia).
curso_area(eng_amb, tecnologia).
curso_area(eng_amb, ambiental).

curso_area(eng_cvl, engenharia).
curso_area(eng_cvl, matematica).

curso_area(turismo, ingles).
curso_area(turismo, humanas).
curso_area(turismo, geografia).

