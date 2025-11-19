INSERT INTO categoria (id, nome, descricao) VALUES
	(0001, 'Higiene', 'Produtos de higiene pessoal'),
	(0002, 'Utensílios', 'Ferramentas variadas'),
	(0003, 'Hortifruti', 'Frutas e verduras'),
	(0004, 'Bebidas', 'Refrigerantes, energéticos, uísques, etc'),
	(0005, 'Açougue', 'Carnes, peixes e outros perecíveis')
ON CONFLICT (nome) DO NOTHING;

SELECT * FROM categoria;