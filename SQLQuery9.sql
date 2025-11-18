CREATE DATABASE ex9
GO
USE ex9
GO
CREATE TABLE editora (
codigo INT NOT NULL,
nome VARCHAR(30) NOT NULL,
site VARCHAR(40) NULL
PRIMARY KEY (codigo)
)
GO
CREATE TABLE autor (
codigo INT NOT NULL,
nome VARCHAR(30) NOT NULL,
biografia VARCHAR(100) NOT NULL
PRIMARY KEY (codigo)
)
GO
CREATE TABLE estoque (
codigo INT NOT NULL,
nome VARCHAR(100) NOT NULL UNIQUE,
quantidade INT NOT NULL,
valor DECIMAL(7,2) NOT NULL CHECK(valor > 0.00),
codEditora INT NOT NULL,
codAutor INT NOT NULL
PRIMARY KEY (codigo)
FOREIGN KEY (codEditora) REFERENCES editora (codigo),
FOREIGN KEY (codAutor) REFERENCES autor (codigo)
)
GO
CREATE TABLE compra (
codigo INT NOT NULL,
codEstoque INT NOT NULL,
qtdComprada INT NOT NULL,
valor DECIMAL(7,2) NOT NULL,
dataCompra DATE NOT NULL
PRIMARY KEY (codigo, codEstoque, dataCompra)
FOREIGN KEY (codEstoque) REFERENCES estoque (codigo)
)
GO
INSERT INTO editora VALUES
(1,'Pearson','www.pearson.com.br'),
(2,'Civilização Brasileira',NULL),
(3,'Makron Books','www.mbooks.com.br'),
(4,'LTC','www.ltceditora.com.br'),
(5,'Atual','www.atualeditora.com.br'),
(6,'Moderna','www.moderna.com.br')
GO
INSERT INTO autor VALUES
(101,'Andrew Tannenbaun','Desenvolvedor do Minix'),
(102,'Fernando Henrique Cardoso','Ex-Presidente do Brasil'),
(103,'Diva Marilia Flemming','Professora adjunta da UFSC'),
(104,'David Halliday','Ph.D. da University of Pittsburgh'),
(105,'Alfredo Steinbruch','Professor de Matematica da UFRS e da
PUCRS'),
(106,'Willian Roberto Cereja','Doutorado em Linguistica Aplicada e
Estudos da Linguagem'),
(107,'William Stallings','Doutorado em Ciencias da Computacão pelo
MIT'),
(108,'Carlos Morimoto','Criador do Kurumin Linux')
GO
INSERT INTO estoque VALUES
(10001,'Sistemas Operacionais Modernos ',4,108.00,1,101),
(10002,'A Arte da Política',2,55.00,2,102),
(10003,'Calculo A',12,79.00,3,103),
(10004,'Fundamentos de Fisica I',26,68.00,4,104),
(10005,'Geometria Analitica',1,95.00,3,105),
(10006,'Gramática Reflexiva',10,49.00,5,106),
(10007,'Fundamentos de Fisica III',1,78.00,4,104),
(10008,'Calculo B',3,95.00,3,103)
GO
INSERT INTO compra VALUES
(15051,10003,2,158.00,'04/07/2024'),
(15051,10008,1,95.00,'04/07/2024'),
(15051,10004,1,68.00,'04/07/2024'),
(15051,10007,1,78.00,'04/07/2024'),
(15052,10006,1,49.00,'05/07/2024'),
(15052,10002,3,165.00,'05/07/2024'),
(15053,10001,1,108.00,'05/07/2024'),
(15054,10003,1,79.00,'06/08/2024'),
(15054,10008,1,95.00,'06/08/2024')

--Ex1
SELECT DISTINCT es.nome AS nome_livro, es.valor,
	ed.nome AS nome_editora,
	au.nome AS nome_autor
FROM estoque es INNER JOIN  editora ed
ON es.codEditora = ed.codigo
INNER JOIN autor au
ON es.codAutor = au.codigo
INNER JOIN compra co
ON es.codigo = co.codEstoque

--Ex2
SELECT es.nome AS nome_livro,
	co.qtdComprada, co.valor
FROM estoque es INNER JOIN  compra co
ON es.codigo = co.codEstoque
WHERE co.codigo = 15051

--Ex3
SELECT es.nome,
	CASE WHEN LEN(ed.site) > 10
		THEN
			SUBSTRING(ed.site, 5, LEN(ed.site))
		ELSE
			ed.site
	END AS site_livro
FROM estoque es INNER JOIN editora ed
ON es.codEditora = ed.codigo
WHERE ed.nome = 'Makron books'

--Ex4
SELECT es.nome,
	au.biografia
FROM estoque es INNER JOIN autor au
ON es.codAutor = au.codigo
WHERE au.nome = 'David Halliday'

--Ex5
SELECT co.codigo, co.qtdComprada
FROM estoque es INNER JOIN compra co
ON es.codigo = co.codEstoque
WHERE es.nome = 'Sistemas Operacionais Modernos'

--Ex6
SELECT es.quantidade, es.nome, es.quantidade, es.valor
FROM estoque es LEFT OUTER JOIN compra co
ON es.codigo = co.codEstoque
WHERE co.codEstoque IS NULL

--Ex7
SELECT es.quantidade, es.nome, es.quantidade, es.valor
FROM compra co LEFT OUTER JOIN estoque es
ON es.codigo = co.codEstoque
WHERE co.codEstoque IS NULL

--Ex8
SELECT ed.nome,
	CASE WHEN LEN(ed.site) > 10
		THEN
			SUBSTRING(ed.site, 5, LEN(ed.site))
		ELSE
			ed.site
	END AS site_livro
FROM editora ed
WHERE ed.codigo NOT IN(
	SELECT codEditora
	FROM estoque
)

--Ex9
SELECT au.nome,
	CASE WHEN au.biografia LIKE 'Doutorado%'
		THEN
			'Ph.D.' + SUBSTRING(au.biografia, 10, LEN(au.biografia))
		ELSE
			au.biografia
	END AS biografia
FROM autor au
WHERE au.codigo NOT IN(
	SELECT codAutor
	FROM estoque
)

--Ex10
SELECT MAX(es.valor) as maior_valor,
	au.nome
FROM estoque es INNER JOIN autor au
ON es.codAutor = au.codigo
GROUP BY au.nome
ORDER BY maior_valor DESC

--Ex11
SELECT co.codigo,
	SUM(co.qtdComprada) as total_livros,
	SUM(co.valor) as total_compra
FROM compra co
GROUP BY co.codigo
ORDER BY co.codigo ASC

--Ex12
SELECT ed.nome,
	CAST(AVG(es.valor) AS DECIMAL(7,2)) AS media_valores
FROM estoque es INNER JOIN editora ed
ON es.codEditora = ed.codigo
GROUP BY ed.nome
ORDER BY media_valores ASC

--Ex13
SELECT es.nome AS nome_livro, es.quantidade,
	ed.nome AS nome_editora,
	CASE WHEN LEN(ed.site) > 10
		THEN
			SUBSTRING(ed.site, 5, LEN(ed.site))
		ELSE
			ed.site
		END AS site_livro,
	CASE WHEN es.quantidade < 5
		THEN 
			'Produto Em Ponto de Pedido'
		ELSE
			CASE WHEN es.quantidade <=10
				THEN 
					'Produto Acabando'
				ELSE
					'Estoque Suficiente'
			END
	END AS status_livro
FROM estoque es INNER JOIN editora ed
ON es.codEditora = ed.codigo
ORDER BY es.quantidade ASC

--Ex14
SELECT es.codigo, es.nome AS nome_livro,
	au.nome AS nome_autor,
	CASE WHEN ed.site IS NOT NULL
		THEN 
			ed.nome + ' ' + ed.site
		ELSE
			ed.nome
		END AS info_editora
FROM estoque es INNER JOIN editora ed
ON es.codEditora = ed.codigo
INNER JOIN autor au
ON es.codAutor = au.codigo

--Ex15
SELECT co.codigo,
	DATEDIFF(DAY, co.dataCompra, GETDATE()) AS diff_dias,
	DATEDIFF(MONTH, co.dataCompra, GETDATE()) AS diff_meses
FROM compra co 

--Ex16
SELECT co.codigo,
	SUM(co.valor) AS valor_compra
FROM compra co
GROUP BY co.codigo
HAVING SUM(co.valor) > 200.00
