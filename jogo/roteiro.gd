extends RefCounted
# Título, alvo, instrução, personagem e fala de entrada, ação.
const ATOS=[
["O livro das águas",Vector3(0,0,-33),"Derrube o vigia junto ao moinho","Lia","Nilo, a escritura da nascente está com o vigia de Bentes. É nossa última prova.","combate"],
["Marca a ferro",Vector3(-5.5,0,-13),"Procure o ferreiro","Téo","Há uma segunda marca na capa. Gravei aquele ferro para o xerife.","visita"],
["A tinta e o pó",Vector3(5.5,0,-2),"Intercepte o correio","Lia","Antes de virar xerife, Vítor falsificava selos. Veja quem recebeu a última remessa.","visita"],
["Fôlego curto",Vector3(10,0,-46),"Leve a égua de sela até o acampamento","Nilo","Se eu voltar a pé pela estrada vão me reconhecer. Preciso de uma sela.","cavalo"],
["Mesa para doze",Vector3(10,0,-46),"Cace um cervo e volte à fogueira","Dora","A água já não chega aqui. Se trouxer carne eu ponho mais uma panela no fogo.","caca"],
["O preço da sede",Vector3(1,0,-86),"Examine a barragem no rio","Nilo","O rio não secou. Alguém fechou a comporta da mina.","visita"],
["Pavio molhado",Vector3(-62,0,-55),"Vença o guarda da mina","Téo","A quadrilha dos Cães de Sal guarda ali as novas matrizes do selo.","combate"],
["Cinco rodas",Vector3(5.5,0,20),"Traga a carroça de volta ao estábulo","Dora","Achei um eixo sobressalente. Com a carroça inteira eu tiro as famílias do vale.","carroca"],
["O cofre vazio",Vector3(-5.5,0,9),"Entre em ação no banco","Lia","Não quero o dinheiro. Quero os títulos de dívida que compraram com ele.","roubo"],
["Rastro no vau",Vector3(1,0,-86),"Despiste a lei e chegue à margem","Nilo","Se cruzar o leito agora eles perdem o rastro. Os papéis vão na bota.","fuga"],
["Duas testemunhas",Vector3(-5.5,0,20),"Encontre a testemunha no hotel","Téo","Quem lacrou o cofre dorme no Astro. Ele só fala com quem ainda tem nome na rua.","honra"],
["O sino rachado",Vector3(3,0,-17),"Vença o pistoleiro em duelo","Ivo","Só uma bala, Nilo. Quem ficar de pé responde pela cidade.","duelo"],
["Caixa de pregos",Vector3(-5.5,0,-24),"Busque as provisões no armazém","Dora","O povo vai abrir uma vala à mão. Preciso de pás, madeira e pregos.","visita"],
["Fora do cerco",Vector3(10,0,-46),"Escolte Téo a pé até o acampamento","Téo","Não me deixe para trás. Conheço um caminho por baixo da comporta.","escolta"],
["Aço na margem",Vector3(1,0,-84),"Proteja o vau dos Cães de Sal","Nilo","Os homens de Bentes chegaram primeiro. Atravesso quando o fogo cessar.","combate"],
["O nome de Lia",Vector3(5.5,0,-2),"Abra a carta no correio","Lia","Bentes é meu pai. Se eu assinar a denúncia, perco tudo que era da minha mãe.","visita"],
["Folha de pagamento",Vector3(5.5,0,-24),"Tome a folha na cantina","Dora","A prova do suborno está na gaveta. Leve também o livro de fiado.","roubo"],
["Lei de aluguel",Vector3(5.5,0,-13),"Desafie o xerife","Vítor","Acha que o povo vai eleger um ladrão de cavalos? Saque logo.","duelo"],
["Os últimos mourões",Vector3(-62,0,-55),"Chegue à mina livre da perseguição","Téo","A corrente leva as cercas se eu puxar esta alavanca. Vá na frente.","fuga"],
["A quem pertence o rio",Vector3(10,0,-46),"Decida o futuro do vale na fogueira","Lia","A água correu. Basta uma assinatura para passar o vale ao povo ou ao novo dono.","escolha"]]
const FINAIS=["O dono da seca — Nilo compra o vale. O primeiro portão novo traz seu nome.","A última travessia — A água é livre. A cidade pede que Nilo parta antes da manhã.","Terra comum — Lia lê a escritura em praça aberta. Pela primeira vez Nilo fica para a colheita."]
