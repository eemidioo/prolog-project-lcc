# Sistema de Recomendação de Cursos

Projeto da disciplina de **Lógica para Ciências da Computação**, desenvolvido em **Prolog**.

## Tema

**Sistema de recomendação de cursos:** sugerir cursos de acordo com os **interesses** e os **conhecimentos prévios** do usuário.

## Objetivo

O sistema mantém uma base de conhecimento com áreas de conhecimento, cursos, interesses dos usuários e conhecimentos prévios. A partir dela, recomenda cursos que:

1. tenham relação com as áreas de interesse do usuário;
2. sejam compatíveis com os conhecimentos prévios que ele já possui.

Quando o usuário tem interesse em um curso mas ainda não possui algum conhecimento exigido, o sistema também informa **quais áreas precisam ser estudadas antes**.

## Estrutura do projeto

```
.
├── sistema-curso.pl        # Arquivo principal: carrega os módulos e executa a demonstração
├── src/
│   ├── areas.pl            # Fatos: áreas de conhecimento
│   ├── cursos.pl           # Fatos: cursos, áreas de cada curso e requisitos
│   ├── usuarios.pl         # Fatos: usuários, interesses e conhecimentos prévios
│   └── regras.pl           # Regras de recomendação e interface com o usuário
└── README.md
```

## Como executar

Requer o **SWI-Prolog** instalado.

```bash
swipl -s sistema-curso.pl
```

Ao carregar, o predicado `main/0` é executado automaticamente: ele mostra as recomendações dos usuários cadastrados e depois solicita o cadastro de um novo usuário (nome, interesses e conhecimentos prévios).

Também é possível carregar apenas as regras e fazer consultas manualmente:

```prolog
?- [src/regras].
```

## Base de conhecimento

### Áreas (`src/areas.pl`)

16 áreas: `matematica`, `saude`, `artes`, `tecnologia`, `ingles`, `humanas`, `geografia`, `ciencias`, `medicina`, `engenharia`, `agricultura`, `ambiental`, `biologia` e `pedagogia`.

### Cursos (`src/cursos.pl`)

| Curso | Áreas de interesse (`curso_area/2`) | Conhecimentos exigidos (`requisito/2`) |
|---|---|---|
| `cienc_comp` | matemática, ciências, inglês, tecnologia | matemática, tecnologia |
| `desg_gr` | tecnologia, inglês, artes | artes |
| `eng_amb` | engenharia, biologia, tecnologia, ambiental | biologia |
| `eng_cvl` | engenharia, matemática | matemática |
| `turismo` | inglês, humanas, geografia | inglês |

### Usuários (`src/usuarios.pl`)

| Usuário | Interesses (`interesse/2`) | Conhecimentos prévios (`conhecimento_previo/2`) |
|---|---|---|
| `gabriel` | inglês, ciências | inglês, matemática, tecnologia |
| `ana` | artes, tecnologia | artes, tecnologia |
| `emidio` | medicina | artes, biologia, tecnologia |

## Regras implementadas (`src/regras.pl`)

1. **`afinidade(Usuario, Curso, N)`** — conta quantas áreas de interesse do usuário o curso cobre.
2. **`atende_requisitos(Usuario, Curso)`** — verdadeiro se o usuário possui **todos** os conhecimentos prévios exigidos pelo curso.
3. **`lacunas(Usuario, Curso, Lacunas)`** — lista os conhecimentos prévios que faltam para o curso (retorna `[]` quando não falta nada).
4. **`recomendar(Usuario, Curso)`** — recomendação forte: o usuário tem interesse **e** atende a todos os requisitos.
5. **`recomendar_com_lacunas(Usuario, Curso)`** — o usuário tem interesse, mas ainda precisa adquirir algum conhecimento prévio.
6. **`pontuacao(Usuario, Curso, Pontos)`** — pontua a recomendação: 10 pontos por área de interesse atendida e 5 pontos por conhecimento prévio exigido e já dominado.
7. **`melhores_cursos(Usuario, Cursos)`** — cursos recomendados, ordenados da maior para a menor pontuação.

Predicados auxiliares de consulta: `cursos_recomendados/2` e `num_cursos_recomendados/3`.

## Exemplos de consultas

### 1. Cursos recomendados para um usuário

```prolog
?- cursos_recomendados(gabriel, Cursos).
Cursos = [cienc_comp, turismo].
```

Gabriel tem interesse em inglês e ciências e possui os conhecimentos exigidos por Ciência da Computação e Turismo.

### 2. Ranking dos melhores cursos

```prolog
?- melhores_cursos(gabriel, Cursos).
Cursos = [cienc_comp, turismo].
```

### 3. Cursos de interesse que exigem conhecimentos prévios

```prolog
?- recomendar_com_lacunas(gabriel, Curso), lacunas(gabriel, Curso, Lacunas).
Curso = desg_gr,
Lacunas = [artes].
```

Gabriel tem interesse em Design Gráfico (por causa de inglês), mas ainda não possui conhecimento prévio em artes.

### 4. Verificação de requisitos

```prolog
?- atende_requisitos(ana, desg_gr).
true.
```

Ana possui o conhecimento prévio em artes exigido por Design Gráfico.

### 5. Lacunas de conhecimento de um usuário em um curso

```prolog
?- lacunas(ana, cienc_comp, Lacunas).
Lacunas = [matematica].
```

Ana tem interesse em tecnologia (área de Ciência da Computação), mas ainda precisa de matemática.

### 6. Quantidade de áreas de interesse cobertas por um curso

```prolog
?- num_cursos_recomendados(gabriel, cienc_comp, N).
N = 2.
```

O curso de Ciência da Computação cobre duas áreas de interesse de Gabriel: inglês e ciências.

### 7. Usuário sem cursos correspondentes

```prolog
?- cursos_recomendados(emidio, Cursos).
Cursos = [].
```

Emídio tem interesse em medicina, área que não é coberta por nenhum curso da base; por isso a lista é vazia (e não ocorre erro).

## Cadastro de novos usuários

O predicado `cadastrar_usuario/1` pergunta o nome, as áreas de interesse e os conhecimentos prévios, validando cada área contra a base `area/1` e gravando os fatos com `assertz/1`.

```prolog
?- cadastrar_usuario(Nome).
Nome do usuario: joao
Areas disponiveis:
  - matematica
  ...
Digite suas areas de interesse, separadas por virgula: matematica, tecnologia
Digite suas areas de conhecimento previo, separadas por virgula: matematica, ingles

Nome = joao.
```
