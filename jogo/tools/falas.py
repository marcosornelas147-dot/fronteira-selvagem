"""Prepara planilha PT-BR de dublagem a partir das falas do jogo."""
import csv,re,json
from pathlib import Path
script=Path('roteiro.gd').read_text()
game=Path('game.gd').read_text()
acts=[re.findall(r'"([^"]*)"',line) for line in script.splitlines() if line.startswith('["')]
def lista(nome,s=game):
 return json.loads(re.search('const '+nome+r'=(\[.*\])',s).group(1))
assert len(acts)==20
intencoes=[
'Baixo e urgente. Enfatize última prova.',
'Reconhece o próprio trabalho e baixa a voz no nome do cliente.',
'Mantenha o foco na pista do correio.',
'Fala para si, antes de escolher a montaria.',
'Firme, com a naturalidade de quem cozinha para muita gente.',
'Respira e muda o tom quando percebe a fraude.',
'Indica a mina sem se aproximar da entrada.',
'Entusiasmo contido ao reconhecer o eixo.',
'Breve pausa depois de dinheiro.',
'Sem fôlego, enquanto esconde os títulos.',
'Começa em segredo e termina com uma condição.',
'Provoca com calma. Não grite.',
'Enumera as ferramentas sem cerimônia.',
'Fôlego curto, tom de súplica.',
'Comanda o grupo com frases curtas.',
'Confissão íntima. Deixe a dúvida na última palavra.',
'Acelere a segunda frase como um lembrete.',
'Desprezo pela pergunta, irritação na ordem.',
'Voz sobre o barulho da água, sem gritar.',
'Pausa após a primeira frase. Aguarda uma resposta.']
with open('docs/Dublagem.csv','w',encoding='utf-8-sig',newline='') as f:
 w=csv.writer(f)
 w.writerow(['ID','Personagem','Contexto','Texto em português do Brasil','Direção de voz'])
 for i,(titulo,obj,nome,fala,tipo) in enumerate(acts):
  w.writerow([f'ATO_{i+1:02}',nome,titulo,fala,intencoes[i]])
 for i,(nome,fala) in enumerate(zip(lista('PEOPLE'),lista('TALK'))):
  w.writerow([f'RUA_{i+1:02}',nome.split(' • ')[0],nome.split(' • ')[1],fala,'Resposta curta a uma abordagem na rua.'])
 for i,s in enumerate(lista('FINAIS',script)):
  w.writerow([f'FIM_{i+1:02}','Narração','Epílogo',s,'Aguarde um segundo entre o título e o desfecho.'])
 w.writerow(['LIVRO_01','Lia','Escolha na fogueira','Com esse livro podemos provar a fraude. Se Bentes comprar seu silêncio, quem vai dar de beber ao vale?','Baixe a voz na pergunta.'])
