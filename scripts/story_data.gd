class_name StoryData
extends RefCounted

## Base de dados narrativa, historica e tatica de COROA DO PLANALTO.
## Ambientacao: Brasil Medieval em Guerra Civil de Capitanias (inspiracao Kingdom).
## Contem:
## - 6 Capitanias Rivais (cores, brasoes, biomas, doutrinas e lideres)
## - 5 Patentes da Escada Militar (Soldado Raso -> Grande General da Coroa)
## - 6 Batalhas Artesanais em 3 Atos (1.1 ate 3.1) com objetivos escalados por patente
## - 3 Planos Pre-Batalha (Mesa Tatica)
## - Arvore de Comando: Estrategista vs Instintivo (misturavel T1/T2 + Trava Suprema T3)
## - Cronicas Diplomaticas entre Atos + Epilogo
## - Dialogos reativos dos 3 Oficiais do Acampamento (Bento, Sargento Teodoro, Cronista Helena)

const CAPITANIA_ORDER: Array[String] = [
	"coroa_planalto",
	"sertao_vermelho",
	"serra_negra",
	"mata_fechada",
	"confederacao_aguas",
	"costa_alta",
]

const CAPITANIAS: Dictionary = {
	"coroa_planalto": {
		"id": "coroa_planalto",
		"name": "Coroa do Planalto",
		"colors_label": "Azul-Cobalto & Ouro",
		"emblem": "Gaviao-Real",
		"color": Color(0.20, 0.48, 0.86, 1.0),
		"accent": Color(0.92, 0.76, 0.32, 1.0),
		"biome": "Colinas de terra roxa e chuvas de verao",
		"doctrine": "Infantaria versatil de escudos, lancas e comando disciplinado",
		"leader": "Conselho da Coroa (e a ascensao do seu estandarte)",
		"duel_profile": "Disciplina de Vanguarda",
		"summary": "Reino central que tenta impedir a fragmentacao definitiva do Planalto sob o estandarte do Gaviao-Real.",
	},
	"sertao_vermelho": {
		"id": "sertao_vermelho",
		"name": "Liga do Sertao Vermelho",
		"colors_label": "Vermelho-Barro & Ocre",
		"emblem": "Carcara",
		"color": Color(0.84, 0.24, 0.18, 1.0),
		"accent": Color(0.88, 0.62, 0.24, 1.0),
		"biome": "Chapadas, vaus secos e vento quente",
		"doctrine": "Arqueiros de chapada, cargas impetuosas e cavalaria leve de flanco",
		"leader": "General Dom Lourenco (+ Cap. Duarte, Cap. Valerio, Alferes Gaspar)",
		"duel_profile": "Marcial Orgulhoso (abre Circulo de Duelo)",
		"summary": "Senhores guerreiros das terras secas que desprezam burocracia e medem direito de mando no fio da lamina.",
	},
	"serra_negra": {
		"id": "serra_negra",
		"name": "Bastiao da Serra Negra",
		"colors_label": "Cinza-Ferro & Musgo",
		"emblem": "Lobo-Guara",
		"color": Color(0.46, 0.50, 0.54, 1.0),
		"accent": Color(0.42, 0.58, 0.38, 1.0),
		"biome": "Serras estreitas, pedra escura e neblina densa",
		"doctrine": "Muralhas pesadas de escudos, alabardas e bloqueio implacavel de desfiladeiros",
		"leader": "Marechal Severino",
		"duel_profile": "Estrategista Frio (recusa duelo limpo e tranca o heroi atras de escudos)",
		"summary": "Fortaleza montanhesa que nunca caiu em combate frontal; transforma cada garganta de serra em moedor de exercitos.",
	},
	"mata_fechada": {
		"id": "mata_fechada",
		"name": "Irmandade da Mata Fechada",
		"colors_label": "Verde-Mata & Preto",
		"emblem": "Onca-Pintada",
		"color": Color(0.18, 0.54, 0.30, 1.0),
		"accent": Color(0.14, 0.15, 0.16, 1.0),
		"biome": "Floresta cerrada, ravinas e chuva pesada",
		"doctrine": "Tropas leves ocultas na mata, pincas rapidas e emboscadas letais",
		"leader": "Dona Catarina da Mata",
		"duel_profile": "Emboscadora (falso duelo para atrair e interrupcao coordenada de capitaes)",
		"summary": "Cacadores e guerrilheiros da floresta profunda que sangram exercitos inteiros antes mesmo de mostrarem o estandarte.",
	},
	"confederacao_aguas": {
		"id": "confederacao_aguas",
		"name": "Confederacao das Aguas",
		"colors_label": "Turquesa & Dourado",
		"emblem": "Jacare de Ouro",
		"color": Color(0.16, 0.68, 0.72, 1.0),
		"accent": Color(0.92, 0.76, 0.28, 1.0),
		"biome": "Rios largos, vaus fundos e varzeas de lama",
		"doctrine": "Lanceiros de margem, barcacas de suprimento e arqueiros atras da correnteza",
		"leader": "Baltazar das Aguas",
		"duel_profile": "Calculista (usa o terreno para isolar tropas e chama a guarda sob pressao)",
		"summary": "Mercadores-almirantes dos grandes rios; observam a guerra civil vendendo passagem e aguardando quem vai sangrar primeiro.",
	},
	"costa_alta": {
		"id": "costa_alta",
		"name": "Imperio da Costa Alta",
		"colors_label": "Roxo-Imperial & Branco",
		"emblem": "Coroa de Ferro",
		"color": Color(0.54, 0.24, 0.72, 1.0),
		"accent": Color(0.94, 0.94, 0.96, 1.0),
		"biome": "Planicies costeiras e fortalezas de pedra",
		"doctrine": "Exercito completo de elite: cavalaria pesada, besteiros e guarda imperial",
		"leader": "Grao-General Dom Henrique",
		"duel_profile": "Lendario Marcial (luta a cavalo com Aura de Fama propria e exige duelo epico)",
		"summary": "A maior maquina de guerra do litoral; marchou sobre o continente para impor a Coroa de Ferro a todas as Capitanias.",
	},
}

const RANK_ORDER: Array[String] = [
	"recruta",
	"cabo",
	"capitao",
	"coronel",
	"general",
]

const RANKS: Array[Dictionary] = [
	{
		"id": "recruta",
		"title": "Soldado Raso",
		"title_upper": "SOLDADO RASO",
		"short": "SOLDADO RASO",
		"order": 0,
		"troops": "Solo",
		"troop_scale": "1 Guerreiro (Linha de Frente)",
		"unlocks": "Combate base, Aparar Perfeito, Esquiva e 3 Estilos de Arma",
		"unlock_list": [
			"Combate corpo-a-corpo com 3 Estilos de Arma (Maestria independente)",
			"Aparar Perfeito, Contra-Ataque (Riposte) e Esquiva sob flechas",
			"Obediencia as ordens de linha do Sargento Teodoro",
		],
		"next_hint": "Derrube o Alferes Gaspar no Vau Seco (1.1) ou quebre a emboscada na Trilha do Barro (1.2) para subir a Cabo.",
	},
	{
		"id": "cabo",
		"title": "Cabo (Esquadrao de 5)",
		"title_upper": "CABO (ESQUADRAO DE 5)",
		"short": "CABO (5)",
		"order": 1,
		"troops": "Esquadrao de 5",
		"troop_scale": "5 Homens (Esquadrao de Flanco)",
		"unlocks": "Formacoes [Z/X/C] + Olhar de General [V] + Delegacao para Bento",
		"unlock_list": [
			"Formacoes Taticas ao vivo: [Z] Cunha, [X] Muralha, [C] Pinca",
			"Olhar de General [V] (2 cargas taticas em camera lenta)",
			"Delegacao de tarefas no Acampamento para Bento (com risco real)",
		],
		"next_hint": "Rompa a subida da Colina Vermelha (1.3), derrote o Capitao Duarte em duelo e tome o estandarte do topo.",
	},
	{
		"id": "capitao",
		"title": "Capitao de Companhia (100)",
		"title_upper": "CAPITAO DE COMPANHIA (100)",
		"short": "CAPITAO (100)",
		"order": 2,
		"troops": "Companhia de 100",
		"troop_scale": "Companhia de 100 (Ala Tatica)",
		"unlocks": "Cavalo de Guerra [H] + Tenente Bento (Ala Independente) + Plano Pre-Batalha + Ramos de Comando",
		"unlock_list": [
			"Cavalo de Guerra [H] para cruzar o campo e liderar cargas montadas",
			"Tenente Bento comanda ala independente e libera sabotagem de arqueiros",
			"Plano Pre-Batalha na Mesa Tatica (Vanguarda, Muralha ou Flanco de Bento)",
			"Ramos de Comando completos (Estrategista vs Instintivo) + 3 cargas de Olhar [V]",
		],
		"next_hint": "Rompa as duas linhas de escudos do Marechal Severino no Desfiladeiro da Neblina (2.1).",
	},
	{
		"id": "coronel",
		"title": "Mestre de Campo (1.000)",
		"title_upper": "MESTRE DE CAMPO (1.000)",
		"short": "MESTRE (1.000)",
		"order": 3,
		"troops": "Batalhao de 1.000",
		"troop_scale": "Batalhao de 1.000 (Forca de Impacto)",
		"unlocks": "Especializacao Suprema + 4 cargas Olhar de General [V] + Reforco de Elite",
		"unlock_list": [
			"Especializacao Suprema em plena forca (Leitura de Brecha ou Grito da Virada)",
			"4 cargas de Olhar de General [V] para reger grandes frentes",
			"Reforco de Elite da Coroa entrando nas batalhas decisivas",
		],
		"next_hint": "Sobreviva a emboscada da Onca e derrote Dona Catarina da Mata (2.2) para alcancar o posto maximo.",
	},
	{
		"id": "general",
		"title": "Grande General da Coroa",
		"title_upper": "GRANDE GENERAL DA COROA",
		"short": "GENERAL",
		"order": 4,
		"troops": "Exercito da Coroa",
		"troop_scale": "Exercito da Coroa (Comando Supremo)",
		"unlocks": "Aura Maxima de Fama e Comando Supremo na Batalha Final",
		"unlock_list": [
			"Aura Maxima de Fama no Front (ate +38% Moral inicial e presenca avassaladora)",
			"Comando Supremo das alas da Coroa do Planalto na Batalha da Coroa de Ferro",
			"Direito historico de unificar as Capitanias sob o Gaviao-Real",
		],
		"next_hint": "Encare o Grao-General Dom Henrique na Batalha da Coroa de Ferro (3.1) e sele a unificacao do Planalto!",
	},
]

const BATTLE_ORDER: Array[String] = [
	"1.1",
	"1.2",
	"1.3",
	"2.1",
	"2.2",
	"2.3",
	"3.1",
]

const BATTLES: Array[Dictionary] = [
	{
		"id": "1.1",
		"act": 1,
		"act_title": "Ato I · Fronteira do Sertao Vermelho",
		"title": "Ato I · O Choque do Vau Seco",
		"short_title": "1.1 O Vau Seco",
		"enemy_faction": "sertao_vermelho",
		"enemy_faction_name": "Liga do Sertao Vermelho",
		"enemy_color": Color(0.84, 0.24, 0.18, 1.0),
		"biome": "Rio raso, margens de lama e barranco de arqueiros",
		"weather": "Vento seco da chapada",
		"boss_name": "Alferes Gaspar",
		"boss_title": "Porta-Estandarte da Liga",
		"boss_archetype": "Marcial · Circulo de Duelo",
		"duel_style": "circulo",
		"briefing": "A Liga do Sertao Vermelho atravessou o Vau Seco ao amanhecer para cortar nossa estrada de suprimentos.\nVoce marcha na primeira fila sob o Sargento Teodoro, com agua rasa nos tornozelos e flechas descendo da chapada.\nSe a margem ceder, toda a fronteira do Planalto abre sangrando para o General Dom Lourenco.",
		"rival_quote": "'Mostrem-me quem tem coragem de cruzar o barro vermelho! Meu estandarte nao recua um palmo!' — Alferes Gaspar",
		"basic_obj_by_rank": {
			"recruta": "Obedecer as ordens do Sargento Teodoro e segurar a margem ate o reforco aliado chegar.",
			"cabo": "Segurar o vau com seu esquadrao de 5 usando formacoes [Z/X/C] ate o reforco aliado romper o cerco.",
			"capitao": "Dominar a travessia do vau com sua ala e impedir qualquer perda da linha central.",
			"coronel": "Esmagar a vanguarda da Liga no vau sem deixar os arqueiros da chapada ditar o ritmo.",
			"general": "Aniquilar o destacamento da Liga no Vau Seco como demonstracao de forca da Coroa.",
		},
		"feat_obj_by_rank": {
			"recruta": "Encarar e derrotar o Alferes Gaspar no Circulo de Duelo e reagrupar os sobreviventes -> Promocao a CABO (5).",
			"cabo": "Derrubar o Alferes Gaspar em duelo limpo protegendo Teodoro e todo o esquadrao -> Distincao de Fama.",
			"capitao": "Abater Gaspar rapidamente e tomar a margem sem perder oficiais -> Gloria de Fronteira.",
			"coronel": "Romper o vau em tempo recorde e abater Gaspar sem usar carga medica -> Fama de Batalhao.",
			"general": "Vencer Gaspar intacto e manter a moral da Coroa acima de 80% -> Lenda do Planalto.",
		},
		"reward_fame_basic": 25,
		"reward_fame_feat": 60,
		"promotion_target": "cabo",
		"unlock_requires": [],
	},
	{
		"id": "1.2",
		"act": 1,
		"act_title": "Ato I · Fronteira do Sertao Vermelho",
		"title": "Ato I · Emboscada na Trilha do Barro",
		"short_title": "1.2 Trilha do Barro",
		"enemy_faction": "sertao_vermelho",
		"enemy_faction_name": "Liga do Sertao Vermelho",
		"enemy_color": Color(0.84, 0.24, 0.18, 1.0),
		"biome": "Mata fechada, atoleiro e 2 carrocas de flechas",
		"weather": "Chuva cerrada",
		"boss_name": "Capitao Valerio",
		"boss_title": "Mestre de Batedores da Liga",
		"boss_archetype": "Estrategista · Recusa Duelo",
		"duel_style": "recusa",
		"briefing": "Sob chuva pesada, nossa coluna principal avanca pela Trilha do Barro rumo a Colina Vermelha.\nO Capitao Valerio escondeu escudeiros e batedores no mato fechado para sangrar a marcha e proteger duas carrocas de flechas.\nEle nao aceita duelos honrados: vai trancar voce atras de escudos enquanto suas flechas castigam quem vacilar.",
		"rival_quote": "'Duelo? Isso e teatro para tolos! Fechem os escudos e deixem a lama engolir esses caes do Planalto!' — Capitao Valerio",
		"basic_obj_by_rank": {
			"recruta": "Ajudar a romper a emboscada na trilha e escoltar a linha principal atraves do atoleiro.",
			"cabo": "Liderar o Esquadrao de 5 no flanco da mata e escoltar a coluna principal sob chuva.",
			"capitao": "Desarmar a emboscada da trilha com sua Companhia e garantir passagem limpa para o comboio.",
			"coronel": "Neutralizar os batedores na mata fechada sem perder a iniciativa da marcha.",
			"general": "Limpar toda a Trilha do Barro e impedir qualquer fuga dos suprimentos da Liga.",
		},
		"feat_obj_by_rank": {
			"recruta": "Invadir a mata, incendiar as 2 carrocas de flechas e abater o Capitao Valerio -> Promocao a CABO (5).",
			"cabo": "Usar Olhar [V] e formacoes para queimar as 2 carrocas e abater Valerio sem perder o esquadrao -> Distincao de Cabo.",
			"capitao": "Queimar as 2 carrocas e executar Valerio antes que sua guarda se reorganize -> Grande Fama.",
			"coronel": "Destruir as 2 carrocas e o Capitao Valerio com baixas minimas sob chuva -> Prestigio Supremo.",
			"general": "Esmagar a emboscada de Valerio sem recuar um passo e queimar todo o comboio -> Fama Maxima.",
		},
		"reward_fame_basic": 30,
		"reward_fame_feat": 70,
		"promotion_target": "cabo",
		"unlock_requires": [],
	},
	{
		"id": "1.3",
		"act": 1,
		"act_title": "Ato I (Climax) · Fronteira do Sertao Vermelho",
		"title": "Ato I (Climax) · A Passagem da Colina Vermelha",
		"short_title": "1.3 Colina Vermelha",
		"enemy_faction": "sertao_vermelho",
		"enemy_faction_name": "Liga do Sertao Vermelho",
		"enemy_color": Color(0.84, 0.24, 0.18, 1.0),
		"biome": "Subida ingreme, chuva de flechas e estandarte do topo",
		"weather": "Vento cortante no cume",
		"boss_name": "Capitao Duarte",
		"boss_title": "Lanca do Topo (sob General Dom Lourenco)",
		"boss_archetype": "Marcial Orgulhoso · Duelo no Topo",
		"duel_style": "circulo_interrompido",
		"briefing": "A Colina Vermelha decide todo o Ato I: quem controla o cume controla a fronteira inteira do Sertao.\nO Capitao Duarte segura o topo sob chuva de flechas enquanto o General Dom Lourenco observa da retaguarda pronto para contra-atacar.\nE hora de subir a ladeira de ferro na mao, derrubar o estandarte do Carcara e provar que voce merece comandar cem homens.",
		"rival_quote": "'Suba se tiver folego, soldadinho da Coroa! O cume da Colina Vermelha e o altar dos guerreiros de verdade!' — Capitao Duarte",
		"basic_obj_by_rank": {
			"recruta": "Apoiar a subida do exercito aliado e segurar o flanco inferior ate a linha principal firmar posicao.",
			"cabo": "Romper a primeira barreira de arqueiros com seu esquadrao de 5 e abrir brecha na ladeira.",
			"capitao": "Sustentar a ofensiva na subida da colina sob chuva de flechas ate a retirada da Liga.",
			"coronel": "Conquistar a encosta e forcar o recuo da retaguarda do General Dom Lourenco.",
			"general": "Tomar a Colina Vermelha e quebrar a espinha dorsal da Liga do Sertao Vermelho.",
		},
		"feat_obj_by_rank": {
			"recruta": "Subir ao topo sob flechas, derrotar o Capitao Duarte em duelo e tomar o estandarte -> Promocao a CABO (5).",
			"cabo": "Aceitar o Circulo de Duelo contra o Capitao Duarte (com Bento barrando invasores) e tomar o topo -> Promocao a CAPITAO (100).",
			"capitao": "Derrubar Duarte no topo e rechacar a investida da guarda de Dom Lourenco -> Gloria de Companhia.",
			"coronel": "Tomar o estandarte do topo sem recuar e vencer Duarte em duelo -> Fama do Planalto.",
			"general": "Humilhar a vanguarda de Dom Lourenco tomando a colina em carga imparavel -> Lenda Viva.",
		},
		"reward_fame_basic": 40,
		"reward_fame_feat": 90,
		"promotion_target": "capitao",
		"unlock_requires": ["1.1", "1.2"],
		"unlock_mode": "any",
	},
	{
		"id": "2.1",
		"act": 2,
		"act_title": "Ato II · Guerra das Capitanias",
		"title": "Ato II · O Desfiladeiro da Neblina",
		"short_title": "2.1 Desfiladeiro da Neblina",
		"enemy_faction": "serra_negra",
		"enemy_faction_name": "Bastiao da Serra Negra",
		"enemy_color": Color(0.46, 0.50, 0.54, 1.0),
		"biome": "Serra estreita, pedra escura e 2 linhas de bloqueio",
		"weather": "Neblina densa",
		"boss_name": "Marechal Severino",
		"boss_title": "Martelo do Bastiao da Serra Negra",
		"boss_archetype": "Estrategista Frio · Muralha de Escudos Pesados",
		"duel_style": "recusa_muralha",
		"briefing": "Com a Liga recuando, o Bastiao da Serra Negra fechou o desfiladeiro do norte para sufocar o avanco da Coroa.\nNa neblina branca onde mal se ve o brilho das alabardas, o Marechal Severino ergueu duas linhas de escudos pesados impenetraveis de frente.\nAqui nao vence quem bate mais forte: vence o comandante que le a brecha, usa o Plano Pre-Batalha e estilhaca a muralha de ferro.",
		"rival_quote": "'A Coroa envia carne fresca contra pedra velha. Na neblina da Serra Negra, sua fama nao atravessa dois metros de escudo.' — Marechal Severino",
		"basic_obj_by_rank": {
			"recruta": "Sobreviver ao choque na garganta da serra e manter viva a primeira brecha aberta na neblina.",
			"cabo": "Romper o primeiro bloqueio de escudos com seu esquadrao e proteger a entrada do desfiladeiro.",
			"capitao": "Segurar sua ala no desfiladeiro sob neblina e empurrar a primeira linha da Serra Negra.",
			"coronel": "Comandar o rompimento coordenado das duas barreiras de escudos na garganta da serra.",
			"general": "Quebrar o bloqueio inteiro da Serra Negra e abrir o corredor do norte para a Coroa.",
		},
		"feat_obj_by_rank": {
			"recruta": "Quebrar as duas linhas de escudos e derrubar o Marechal Severino -> Promocao imediata (+1 Patente).",
			"cabo": "Atravessar a neblina, destruir os dois bloqueios e abater Severino -> Promocao a CAPITAO (100).",
			"capitao": "Estilhacar ambas as muralhas de ferro e derrotar o Marechal Severino -> Promocao a MESTRE DE CAMPO (1.000).",
			"coronel": "Esmagar as duas linhas sem perder Tenente Bento e abater Severino -> Gloria de Mestre de Campo.",
			"general": "Desmontar o plano perfeito de Severino na neblina sem sofrer recuo medico -> Mito Estrategico.",
		},
		"reward_fame_basic": 55,
		"reward_fame_feat": 115,
		"promotion_target": "coronel",
		"unlock_requires": ["1.3"],
		"unlock_mode": "all",
	},
	{
		"id": "2.2",
		"act": 2,
		"act_title": "Ato II · Guerra das Capitanias",
		"title": "Ato II · O Cerco da Onca na Mata",
		"short_title": "2.2 Cerco da Onca",
		"enemy_faction": "mata_fechada",
		"enemy_faction_name": "Irmandade da Mata Fechada",
		"enemy_color": Color(0.18, 0.54, 0.30, 1.0),
		"biome": "Floresta densa e 3 postos de emboscada",
		"weather": "Chuva pesada",
		"boss_name": "Dona Catarina da Mata",
		"boss_title": "Senhora da Onca-Pintada",
		"boss_archetype": "Emboscadora · Falso Duelo com Interrupcao de Capitaes",
		"duel_style": "falso_duelo",
		"briefing": "Enquanto o Bastiao recua, a Irmandade da Mata Fechada cerca nossa marcha na floresta sob temporal cerrado.\nDona Catarina da Mata montou tres postos ocultos entre as arvores para dilacerar nossos flancos com ataques relampago.\nDesconfie ate da lamina dela: quando parecer aceitar um duelo limpo, seus capitaes saltarao da mata para fechar a armadilha.",
		"rival_quote": "'A onca nao ruge antes do bote, comandante. Venha cruzar aco comigo... se conseguir ouvir meus capitaes chegando na chuva.' — Dona Catarina da Mata",
		"basic_obj_by_rank": {
			"recruta": "Sobreviver ao cerco na mata fechada e reagrupar a coluna ate romper a clareira principal.",
			"cabo": "Neutralizar os batedores no flanco e escoltar a ala ate fora da zona de emboscada.",
			"capitao": "Segurar a Companhia contra as pincas da Irmandade e limpar a estrada da floresta.",
			"coronel": "Manter o Batalhao coeso sob chuva pesada e desarmar o cerco da Mata Fechada.",
			"general": "Desmantelar os postos de emboscada e expulsar a Irmandade da rota imperial.",
		},
		"feat_obj_by_rank": {
			"recruta": "Destruir os 3 postos de emboscada e derrotar Dona Catarina apesar da traicao -> Promocao (+1 Patente).",
			"cabo": "Limpar os 3 postos e vencer o falso duelo contra Dona Catarina -> Promocao (+1 Patente).",
			"capitao": "Desarmar os 3 postos e vencer Dona Catarina e seus capitaes invasores -> Promocao (+1 Patente).",
			"coronel": "Destruir os 3 postos de emboscada, sobreviver a interrupcao e derrotar Dona Catarina -> Promocao a GRANDE GENERAL.",
			"general": "Aniquilar todos os 3 postos e derrotar Dona Catarina sem perder um unico oficial -> Lenda da Mata.",
		},
		"reward_fame_basic": 65,
		"reward_fame_feat": 135,
		"promotion_target": "general",
		"unlock_requires": ["2.1"],
		"unlock_mode": "all",
	},
	{
		"id": "2.3",
		"act": 2,
		"act_title": "Ato II (Climax) · Guerra das Capitanias",
		"title": "Ato II (Climax) · A Travessia do Rio Dourado",
		"short_title": "2.3 Rio Dourado",
		"enemy_faction": "confederacao_aguas",
		"enemy_faction_name": "Confederacao das Aguas",
		"enemy_color": Color(0.16, 0.68, 0.72, 1.0),
		"biome": "Rio largo turquesa, 2 vaus de pedra, varzeas de lama e 2 barcacas",
		"weather": "Brisa ribeirinha e sol dourado",
		"boss_name": "Baltazar das Aguas",
		"boss_title": "Almirante do Jacare de Ouro",
		"boss_archetype": "Calculista · Controla os Vaus e Chama a Guarda Sob Pressao",
		"duel_style": "calculista",
		"briefing": "A ultima passagem antes das planicies da Costa Alta pertence a Confederacao das Aguas.\nO Almirante Baltazar das Aguas fechou o Rio Dourado com lanceiros de margem, arqueiros atras da correnteza e duas barcacas de suprimento abastecendo a defesa.\nA varzea de lama trava cavalaria e quem atravessa fora dos dois vaus de pedra vira alvo facil. Incendeie as duas barcacas, quebre o bloqueio e derrube Baltazar!",
		"rival_quote": "'Voce venceu na colina, na serra e na mata... mas no meu rio, o peso da sua armadura trabalha para mim.' — Baltazar das Aguas",
		"basic_obj_by_rank": {
			"recruta": "Atravessar o Rio Dourado pelos vaus firmes e segurar a cabeca de ponte ate o reforco aliado.",
			"cabo": "Romper a guarda da margem norte e garantir a travessia segura da coluna pelo rio.",
			"capitao": "Conquistar a margem norte sem deixar a Companhia atolar na varzea de lama.",
			"coronel": "Neutralizar o bloqueio ribeirinho e assegurar a rota de suprimento para o Ato III.",
			"general": "Esmagar a defesa fluvial da Confederacao das Aguas e abrir caminho para a Costa Alta.",
		},
		"feat_obj_by_rank": {
			"recruta": "Incendiar as 2 Barcacas de Suprimento e derrotar Baltazar das Aguas -> Promocao (+1 Patente).",
			"cabo": "Destruir as 2 Barcacas e vencer Baltazar das Aguas apesar da guarda ribeirinha -> Promocao (+1 Patente).",
			"capitao": "Queimar as 2 Barcacas nos flancos do rio e derrotar Baltazar das Aguas -> Promocao (+1 Patente).",
			"coronel": "Incendiar as 2 Barcacas e derrotar o Almirante Baltazar das Aguas -> Promocao a GRANDE GENERAL.",
			"general": "Incendiar as 2 Barcacas e derrotar Baltazar das Aguas dominando os vaus -> Senhor dos Rios.",
		},
		"reward_fame_basic": 75,
		"reward_fame_feat": 155,
		"promotion_target": "general",
		"unlock_requires": ["2.2"],
		"unlock_mode": "all",
	},
	{
		"id": "3.1",
		"act": 3,
		"act_title": "Ato III (Final) · A Coroa do Planalto",
		"title": "Ato III (Final) · A Batalha da Coroa de Ferro",
		"short_title": "3.1 Coroa de Ferro",
		"enemy_faction": "costa_alta",
		"enemy_faction_name": "Imperio da Costa Alta",
		"enemy_color": Color(0.54, 0.24, 0.72, 1.0),
		"biome": "Fortaleza de pedra e planicie costeira em guerra aberta",
		"weather": "Tempestade costeira e trovoes",
		"boss_name": "Grao-General Dom Henrique",
		"boss_title": "Soberano da Coroa de Ferro",
		"boss_archetype": "Lendario Marcial a Cavalo · Aura de Fama Suprema",
		"duel_style": "lendario_montado",
		"briefing": "Todas as guerras do Planalto convergem para a planicie diante da Fortaleza da Costa Alta.\nO Imperio reuniu cavalaria pesada, besteiros de muralha e a guarda roxo-imperial sob o comando do invencivel Grao-General Dom Henrique.\nA cavalo e envolto em sua propria Aura de Fama, ele aguarda o choque final que decidira quem unifica o Brasil Medieval.",
		"rival_quote": "'De Soldado Raso no barro ate diante da minha fortaleza... Impressionante! Mas so existe espaco para um Grande General sob este ceu!' — Grao-General Dom Henrique",
		"basic_obj_by_rank": {
			"recruta": "Sobreviver a batalha final na planicie e ajudar a quebrar o portao da Fortaleza de Pedra.",
			"cabo": "Abrir brecha na linha de besteiros imperiais e sustentar o avanco ate a fortaleza.",
			"capitao": "Romper a vanguarda da Costa Alta e sustentar o choque contra a cavalaria pesada.",
			"coronel": "Quebrar o eixo defensivo imperial e cercar o quartel-general de Dom Henrique.",
			"general": "Comandar o Exercito da Coroa na guerra total e derrotar a hoste do Imperio da Costa Alta.",
		},
		"feat_obj_by_rank": {
			"recruta": "Enfrentar e derrotar o Grao-General Dom Henrique no choque decisivo -> Promocao + Gloria Final.",
			"cabo": "Romper a guarda imperial e vencer o duelo contra Dom Henrique -> Promocao + Vitoria Epica.",
			"capitao": "Liderar a carga montada e derrubar Dom Henrique em duelo -> Promocao + Triunfo da Coroa.",
			"coronel": "Destruir a guarda imperial e derrotar Dom Henrique em duelo -> Promocao a GRANDE GENERAL UNIFICADOR.",
			"general": "Vencer o duelo lendario contra Dom Henrique e erguer o Gaviao-Real na Fortaleza -> GRANDE GENERAL UNIFICADOR DO PLANALTO!",
		},
		"reward_fame_basic": 100,
		"reward_fame_feat": 200,
		"promotion_target": "general",
		"unlock_requires": ["2.3"],
		"unlock_mode": "all",
	},
]

const PRE_BATTLE_PLAN_ORDER: Array[String] = [
	"vanguarda",
	"muralha",
	"flanco_bento",
]

const PRE_BATTLE_PLANS: Dictionary = {
	"vanguarda": {
		"id": "vanguarda",
		"name": "Vanguarda de Impacto",
		"short": "Vanguarda",
		"start_formation": "wedge",
		"summary": "Comeca em Cunha, +18 Impeto inicial, +12% Dano de carga, -8% defesa de flechas.",
		"pros": "Formacao inicial: Cunha · +18 Impeto inicial · +12% Dano de carga",
		"cons": "-8% defesa contra flechas",
		"bonus_impetus": 18.0,
		"charge_damage_mult": 0.12,
		"arrow_defense_mod": -0.08,
	},
	"muralha": {
		"id": "muralha",
		"name": "Muralha de Aco",
		"short": "Muralha",
		"start_formation": "shieldwall",
		"summary": "Comeca em Muralha, Aliados +22% Vida maxima, +1 Carga Medica de emergencia se Estrategista, velocidade inicial -5%.",
		"pros": "Formacao inicial: Muralha · Aliados +22% Vida max · +1 Carga Medica se Estrategista",
		"cons": "-5% velocidade inicial",
		"ally_hp_mult": 0.22,
		"strategist_extra_medic": 1,
		"move_speed_mod": -0.05,
	},
	"flanco_bento": {
		"id": "flanco_bento",
		"name": "Flanco Oculto com Tenente Bento",
		"short": "Flanco de Bento",
		"start_formation": "pincer",
		"summary": "Comeca em Pinca, Bento e veteranos avancam pelo flanco com +25% dano de flanco, +10% Moral inicial.",
		"pros": "Formacao inicial: Pinca · +25% Dano de flanco (Bento/veteranos) · +10% Moral inicial",
		"cons": "Rende menos se Bento estiver ferido",
		"flank_damage_mult": 0.25,
		"bonus_morale": 10.0,
	},
}

const COMMAND_PERK_ORDER: Array[String] = [
	"strat_officers",
	"strat_maneuver",
	"strat_eye_plus",
	"strat_supreme",
	"inst_veterans",
	"inst_march",
	"inst_fury",
	"inst_supreme",
]

const COMMAND_PERKS: Dictionary = {
	"strat_officers": {
		"id": "strat_officers",
		"branch": "strategist",
		"branch_label": "Estrategista",
		"tier": 1,
		"cost": 1,
		"is_supreme": false,
		"name": "Treino de Oficiais",
		"short": "Treino de Oficiais",
		"desc": "+16% chance de sucesso na delegacao de Bento e +12% Vida do esquadrao.",
	},
	"strat_maneuver": {
		"id": "strat_maneuver",
		"branch": "strategist",
		"branch_label": "Estrategista",
		"tier": 2,
		"cost": 1,
		"is_supreme": false,
		"name": "Manobra Coordenada",
		"short": "Manobra Coordenada",
		"desc": "Trocar formacao [Z/X/C] da 3s de protecao (-25% dano) e recupera +20 Folego.",
	},
	"strat_eye_plus": {
		"id": "strat_eye_plus",
		"branch": "strategist",
		"branch_label": "Estrategista",
		"tier": 2,
		"cost": 1,
		"is_supreme": false,
		"name": "Mapas de Fronteira",
		"short": "Mapas de Fronteira",
		"desc": "+1 Carga de Olhar de General [V] e +2.5s de duracao.",
	},
	"strat_supreme": {
		"id": "strat_supreme",
		"branch": "strategist",
		"branch_label": "Estrategista",
		"tier": 3,
		"cost": 1,
		"is_supreme": true,
		"requires_branch_count": 2,
		"requires_rank": "capitao",
		"name": "ESPECIALIZACAO ESTRATEGISTA: Leitura de Brecha",
		"short": "Leitura de Brecha",
		"desc": "Olhar de General [V] dura 11s, revela todos inimigos/emboscadas no mapa e marca inimigos para sofrerem +28% dano critico por 10s! (Trava Especializacao Instintiva)",
	},
	"inst_veterans": {
		"id": "inst_veterans",
		"branch": "instinctive",
		"branch_label": "Instintivo",
		"tier": 1,
		"cost": 1,
		"is_supreme": false,
		"name": "Ima de Veteranos",
		"short": "Ima de Veteranos",
		"desc": "+20% Fama ganha em batalhas e +10% Moral inicial.",
	},
	"inst_march": {
		"id": "inst_march",
		"branch": "instinctive",
		"branch_label": "Instintivo",
		"tier": 2,
		"cost": 1,
		"is_supreme": false,
		"name": "Marcha Bruta",
		"short": "Marcha Bruta",
		"desc": "Reduz pela metade a lentidao de lama, rio e mata fechada; cavalo sofre menos na lama.",
	},
	"inst_fury": {
		"id": "inst_fury",
		"branch": "instinctive",
		"branch_label": "Instintivo",
		"tier": 2,
		"cost": 1,
		"is_supreme": false,
		"name": "Furia do Front",
		"short": "Furia do Front",
		"desc": "+12% Dano corpo-a-corpo e +25% ganho de Impeto ao golpear ou aparar.",
	},
	"inst_supreme": {
		"id": "inst_supreme",
		"branch": "instinctive",
		"branch_label": "Instintivo",
		"tier": 3,
		"cost": 1,
		"is_supreme": true,
		"requires_branch_count": 2,
		"requires_rank": "capitao",
		"name": "ESPECIALIZACAO INSTINTIVA: Grito da Virada",
		"short": "Grito da Virada",
		"desc": "[R] reagrupa qualquer panico no mapa inteiro, cura +25% da Vida do heroi e dispara Aura Explosiva: +28% dano e +15% velocidade por 8s! (Trava Especializacao Estrategista)",
	},
}

const ACT_CHRONICLES: Dictionary = {
	"act_1": {
		"id": "act_1",
		"act": 1,
		"title": "CRONICA DO ATO I · SANGUE NA FRONTEIRA DO SERTAO",
		"subtitle": "Ano 14 da Guerra das Capitanias · Coroa do Planalto vs. Liga do Sertao Vermelho",
		"body": "O pacto antigo entre as seis Capitanias ruiu sob impostos de ferro e ambicao de fronteira. General Dom Lourenco lancou o estandarte do Carcara sobre o Vau Seco e a Colina Vermelha.\nSem sangue nobre nem cavalo, voce entra na guerra como Soldado Raso — mas cada vitoria extraordinaria no caos pode erguer seu nome da lama ate o comando de exercitos.",
		"diplomatic_note": "Situacao Diplomatica: Bastiao da Serra Negra e Irmandade da Mata Fechada observam em silencio; Confederacao das Aguas cobra pedagio nos rios.",
	},
	"act_2": {
		"id": "act_2",
		"act": 2,
		"title": "CRONICA DO ATO II · A COALIZAO CONTRA O GAVIAO-REAL",
		"subtitle": "Apos a queda da Colina Vermelha · O Planalto chama atencao das Capitanias",
		"body": "A derrota da Liga na Colina Vermelha correu o continente a galope. Temendo a ascensao da Coroa do Planalto, duas potencias fecharam o cerco: o Marechal Severino trancou o Desfiladeiro da Neblina com suas muralhas de ferro, enquanto Dona Catarina da Mata lancou emboscadas na floresta fechada.\nAgora a guerra deixa de ser escaramuca de fronteira — exige cavalo, plano pre-batalha, oficiais treinados e uma doutrina propria de comando.",
		"diplomatic_note": "Virada Diplomatica: A Confederacao das Aguas declarou neutralidade armada nos rios, aguardando quem sobrevivera a Serra e a Mata.",
	},
	"act_3": {
		"id": "act_3",
		"act": 3,
		"title": "CRONICA DO ATO III · A SOMBRA DA COROA DE FERRO",
		"subtitle": "As vesperas da Batalha Final · Imperio da Costa Alta em marcha total",
		"body": "Com a Liga quebrada, a Serra Negra atravessada e a Onca da Mata contida, resta apenas um gigante de pe: o Imperio da Costa Alta.\nGrao-General Dom Henrique reuniu suas legioes roxo-imperiais diante da Fortaleza de Pedra. Os emissarios de todas as Capitanias assistem das colinas ao redor: quem vencer nesta planicie unificara o Brasil Medieval sob uma unica coroa.",
		"diplomatic_note": "Ultimato Imperial: Dom Henrique rejeitou tregua e desafiou pessoalmente o comandante do Gaviao-Real em campo aberto.",
	},
	"epilogue": {
		"id": "epilogue",
		"act": 4,
		"title": "EPILOGO · GRANDE GENERAL UNIFICADOR DO PLANALTO",
		"subtitle": "A Coroa de Ferro caiu · Estandarte do Gaviao-Real erguido na Costa Alta",
		"body": "Quando o estandarte roxo-imperial tombou diante da fortaleza e Dom Henrique baixou a lamina, um silencio raro desceu sobre a planicie costeira — seguido pelo rugido de milhares de guerreiros gritando o seu nome.\nDos tornozelos na lama do Vau Seco ate o comando supremo do Exercito da Coroa, a Cronista Helena selou sua historia em tinta dourada: o Brasil Medieval enfim conhece a paz forjada pela sua estrategia e coragem.",
		"diplomatic_note": "Legado Selado: Voce pode revisitar qualquer uma das 6 batalhas para testar novas armas, planos ou melhorar seu historico de guerra.",
	},
}


static func get_capitania(capitania_id: String) -> Dictionary:
	return CAPITANIAS.get(capitania_id, CAPITANIAS["coroa_planalto"])


static func get_rank(rank_id: String) -> Dictionary:
	for r in RANKS:
		if str(r.get("id", "")) == rank_id:
			return r
	return RANKS[0]


static func get_rank_order(rank_id: String) -> int:
	var r := get_rank(rank_id)
	return int(r.get("order", 0))


static func get_next_rank_id(rank_id: String) -> String:
	var idx := get_rank_order(rank_id)
	if idx + 1 < RANK_ORDER.size():
		return RANK_ORDER[idx + 1]
	return RANK_ORDER[RANK_ORDER.size() - 1]


static func get_battle(battle_id: String) -> Dictionary:
	for b in BATTLES:
		if str(b.get("id", "")) == battle_id:
			return b
	return BATTLES[0]


static func get_battle_basic_obj(battle_id: String, rank_id: String) -> String:
	var b := get_battle(battle_id)
	var by_rank: Dictionary = b.get("basic_obj_by_rank", {})
	if by_rank.has(rank_id):
		return str(by_rank[rank_id])
	return str(by_rank.get("recruta", "Cumprir a ordem da linha e vencer o combate."))


static func get_battle_feat_obj(battle_id: String, rank_id: String) -> String:
	var b := get_battle(battle_id)
	var by_rank: Dictionary = b.get("feat_obj_by_rank", {})
	if by_rank.has(rank_id):
		return str(by_rank[rank_id])
	return str(by_rank.get("recruta", "Derrotar o comandante rival e virar a batalha."))


static func is_battle_unlocked_for_statuses(battle_id: String, statuses: Dictionary) -> bool:
	if str(statuses.get(battle_id, "pendente")) != "pendente":
		return true
	var b := get_battle(battle_id)
	var reqs: Array = b.get("unlock_requires", [])
	if reqs.is_empty():
		return true
	var mode := str(b.get("unlock_mode", "all"))
	if mode == "any":
		for req_id in reqs:
			if str(statuses.get(str(req_id), "pendente")) != "pendente":
				return true
		return false
	for req_id in reqs:
		if str(statuses.get(str(req_id), "pendente")) == "pendente":
			return false
	return true


static func get_pre_battle_plan(plan_id: String) -> Dictionary:
	return PRE_BATTLE_PLANS.get(plan_id, PRE_BATTLE_PLANS["vanguarda"])


static func get_command_perk(perk_id: String) -> Dictionary:
	return COMMAND_PERKS.get(perk_id, {})


static func get_perks_by_branch(branch: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pid in COMMAND_PERK_ORDER:
		var p: Dictionary = COMMAND_PERKS[pid]
		if str(p.get("branch", "")) == branch:
			out.append(p)
	return out


static func get_act_chronicle(chronicle_key: String) -> Dictionary:
	return ACT_CHRONICLES.get(chronicle_key, ACT_CHRONICLES["act_1"])


static func get_current_chronicle_key(campaign: Variant) -> String:
	if campaign == null:
		return "act_1"
	if bool(campaign.campaign_completed):
		return "epilogue"
	var act: int = int(campaign.get_current_act())
	if act >= 3:
		return "act_3"
	if act == 2:
		return "act_2"
	return "act_1"


static func get_officer_dialogue(officer_id: String, campaign: Variant) -> Dictionary:
	var rank_id := str(campaign.rank_id) if campaign != null else "recruta"
	var rank_order := get_rank_order(rank_id)
	var selected_battle := str(campaign.selected_battle) if campaign != null else "1.1"
	var sergeant_status := str(campaign.sergeant_status) if campaign != null else "ativo"
	var bento_status := str(campaign.bento_status) if campaign != null else "saudavel"
	var bento_exp := int(campaign.bento_exp) if campaign != null else 1
	var last_result := str(campaign.last_battle_result) if campaign != null else ""
	var specialization := str(campaign.specialization) if campaign != null else ""
	var completed := bool(campaign.campaign_completed) if campaign != null else false
	var bento_chance := int(campaign.get_bento_success_chance()) if campaign != null else 72
	var avail_cp := int(campaign.get_available_command_points()) if campaign != null else 0
	var b12_status := str(campaign.get_battle_status("1.2")) if campaign != null else "pendente"

	if officer_id == "helena":
		return _build_helena_dialogue(rank_id, rank_order, selected_battle, specialization, avail_cp, completed)

	if officer_id == "teodoro":
		return _build_teodoro_dialogue(sergeant_status, rank_order, selected_battle, completed)

	return _build_bento_dialogue(rank_id, rank_order, bento_status, bento_exp, bento_chance, selected_battle, last_result, b12_status, completed)


static func _build_teodoro_dialogue(sergeant_status: String, rank_order: int, selected_battle: String, completed: bool) -> Dictionary:
	if sergeant_status == "caido":
		var line_dead := "O estandarte rasgado de Teodoro repousa ao lado da fogueira. Os recrutas olham para voce esperando quem vai segurar a linha daqui em diante."
		if completed:
			line_dead = "O estandarte antigo do Sargento Teodoro tremula ao lado do Gaviao-Real vitorioso. A guerra terminou, e cada soldado sabe que sua jornada comecou sob a voz firme dele no Vau Seco."
		elif rank_order >= 2:
			line_dead = "O estandarte de Teodoro acompanha a tenda do seu comando. De recruta na lama a oficial da Coroa, voce honrou o homem que segurou a primeira margem."
		return {
			"name": "SARGENTO TEODORO (IN MEMORIAM)",
			"role": "Antigo Lider do Pelotao · Caiu no Vau Seco",
			"line": line_dead,
			"hint": "Voce pode revisitar a Batalha 1.1 e interceptar o Alferes Gaspar a tempo para salvar Teodoro.",
		}

	if sergeant_status == "salvo":
		var line_saved := "'Voce segurou aquele diabo do Gaspar quando eu achei que o vau ia virar tumulo! Seja como Recruta ou Cabo, voce tem meu respeito inteiro. Na Trilha do Barro o mato vai fechar — nao confie em silencio na floresta.'"
		var hint_saved := "Teodoro sobreviveu! Seu prestigio na Coroa do Planalto subiu (+15 Fama garantidos)."
		if completed:
			line_saved = "'Quem diria, hein? O garoto a quem eu ensinei a levantar o escudo no Vau Seco derrubou o Grao-General Dom Henrique! Eu ja posso pendurar a espada em paz, Grande General.'"
			hint_saved = "Sargento Teodoro testemunhou toda a sua ascensao ate a unificacao do Planalto."
		elif rank_order >= 4 or selected_battle == "3.1":
			line_saved = "'O Imperio da Costa Alta trouxe armadura polida e cavalaria de parada, mas nao tem metade da garra de quem saiu da lama do Vau Seco. De a ordem, General — eu marcho na primeira linha contigo!'"
			hint_saved = "Na Batalha 3.1, respeite a carga montada de Dom Henrique e use Aparar Perfeito ou Lanca Fincada."
		elif selected_battle == "2.3":
			line_saved = "'Baltazar das Aguas acha que rio largo e lama seguram o Planalto! Nao meta o cavalo no meio do lodo: passe pelos dois vaus de pedra, queime as barcacas e enfrente o Jacare de Ouro na margem norte!'"
			hint_saved = "Dica do Veterano: Na 2.3, use os 2 vaus de pedra firme (Oeste e Leste) e aperte [G] para focar o esquadrao!"
		elif rank_order >= 3 or selected_battle == "2.2":
			line_saved = "'Olho vivo nessa mata fechada! Dona Catarina nao luta como soldado da chapada — ela morde pelas costas e some na chuva. Nao deixe seus flancos abertos nem quando ela chamar duelo.'"
			hint_saved = "Dica do Veterano: Na 2.2, destrua os 3 postos de emboscada antes de se isolar contra Dona Catarina."
		elif rank_order >= 2 or selected_battle == "2.1":
			line_saved = "'Capitao de Companhia! Da gosto ver voce na sela e com mapa na mesa. No Desfiladeiro da Neblina, a muralha de Severino quebra quem bate de cabeca baixa — use pinca, Quebra-Muralha ou flanco!'"
			hint_saved = "Dica do Veterano: Escolha o Plano Pre-Batalha certo na Mesa Tatica antes de enfrentar Severino."
		elif selected_battle == "1.3":
			line_saved = "'A Colina Vermelha e ladeira pura debaixo de flecha! Segure o escudo alto na subida, poupe folego para o topo e mostre ao Capitao Duarte o peso do Gaviao-Real.'"
			hint_saved = "Dica do Veterano: Use Muralha [X] sob chuva de flechas e troque para Cunha [Z] ao romper o cume."
		return {
			"name": "SARGENTO TEODORO",
			"role": "Veterano da Coroa do Planalto · Salvo por Voce",
			"line": line_saved,
			"hint": hint_saved,
		}

	return {
		"name": "SARGENTO TEODORO",
		"role": "Comandante da Linha · Pelotao do Vau Seco",
		"line": "'Recruta, limpa essa lamina e presta atencao: a Liga do Sertao Vermelho trancou o Vau Seco com parede de escudos. Quebra o escudo com golpe forte [E], nao pisa na lama se puder evitar e fica de olho na chapada dos arqueiros.'",
		"hint": "Dica tatica: Proteja Teodoro na Fase 2 da 1.1 para manter a moral alta e ganhar +15 Fama extra.",
	}


static func _build_bento_dialogue(
	rank_id: String,
	rank_order: int,
	bento_status: String,
	bento_exp: int,
	bento_chance: int,
	selected_battle: String,
	last_result: String,
	b12_status: String,
	completed: bool
) -> Dictionary:
	if bento_status == "ferido":
		return {
			"name": "TENENTE BENTO (FERIDO)" if rank_order >= 2 else "JOVEM BENTO (FERIDO)",
			"role": "Oficial Aliado · Recuperacao Medica",
			"line": "'Tomei uma pancada feia no ultimo choque, mas ainda fico de pe se precisar... Se passar na tenda do medico no Preparo antes de marchar, o barbeiro fecha esse corte e eu volto 100%.'",
			"hint": "Use 'Revisao do Medico' no Preparo para curar Bento, restaurar delegacoes e ganhar +1 Carga Medica.",
		}

	if completed:
		return {
			"name": "GENERAL-ADJUNTO BENTO",
			"role": "Braco Direito do Unificador (Exp. Nv.%d · %d%% acerto)" % [bento_exp, bento_chance],
			"line": "'Lembra quando a gente tremia de frio esperando a carga do Alferes Gaspar no Vau Seco? Hoje a Coroa de Ferro caiu aos seus pes! Onde voce apontar a espada, o Planalto inteiro marcha atras.'",
			"hint": "Campanha concluida com gloria! Voce pode rejogar qualquer batalha no Mapa de Guerra.",
		}

	if rank_order >= 4:
		return {
			"name": "GENERAL-ADJUNTO BENTO",
			"role": "Comandante da Ala Direita (Exp. Nv.%d · %d%% acerto)" % [bento_exp, bento_chance],
			"line": "'Grande General! Todas as alas estao posicionadas diante da Costa Alta. Dom Henrique e um monstro a cavalo, mas nunca enfrentou quem subiu degrau por degrau desde a lama do sertao. De o sinal da carga!'",
			"hint": "Use [H] Cavalo de Guerra, sua Especializacao Suprema e delegue sabotagem de arqueiros antes da 3.1!",
		}

	if rank_order == 3:
		return {
			"name": "CAPITAO BENTO · IMEDIATO",
			"role": "Batalhao de 1.000 (Exp. Nv.%d · %d%% acerto)" % [bento_exp, bento_chance],
			"line": "'Mestre de Campo! Mil homens respondem ao seu estandarte agora. Na mata de Dona Catarina, deixe minha ala vigiando os flancos — se os capitaes dela invadirem seu duelo, eu seguro o choque!'",
			"hint": "Como Mestre de Campo voce tem 4 cargas de Olhar [V], Cavalo [H] e Reforco de Elite na batalha.",
		}

	if rank_order == 2:
		var line_cap := "'Capitao! Montei nossa ala de cem homens e selei seu Cavalo de Guerra! Agora voce pode escolher o Plano Pre-Batalha na Mesa Tatica e me mandar sabotar os arqueiros inimigos antes do choque.'"
		if selected_battle == "2.1":
			line_cap = "'Capitao, a neblina do Desfiladeiro engole tudo! Se escolher o plano Flanco Oculto na Mesa Tatica, eu levo os veteranos pela pedra alta para abrir a muralha do Marechal Severino.'"
		return {
			"name": "TENENTE BENTO",
			"role": "Comandante de Ala (Exp. Nv.%d · %d%% acerto)" % [bento_exp, bento_chance],
			"line": line_cap,
			"hint": "Capitao libera Cavalo [H], Plano Pre-Batalha, Sabotagem de Arqueiros na delegacao e Especializacao Suprema!",
		}

	if rank_id == "cabo":
		var line_cabo := "'Cabo! Quatro homens ja estao alinhados esperando suas ordens de formacao! Use [Z] Cunha, [X] Muralha contra flechas, [C] Pinca para cercar e [V] Olhar de General para ler o terreno!'"
		if selected_battle == "1.3":
			line_cabo = "'A Colina Vermelha esta logo a frente, Cabo! Dizem que o Capitao Duarte gosta de duelo honrado no topo — se os guardas dele tentarem sujar a roda, eu seguro eles com o esquadrao!'"
		elif b12_status == "destaque_cabo":
			line_cabo = "'Quebrar a muralha do Capitao Valerio na chuva sem perder o esquadrao virou lenda no acampamento! Os oficiais ja falam em voce liderando uma Companhia na Colina Vermelha.'"
		return {
			"name": "BENTO · SEGUNDO DO ESQUADRAO",
			"role": "Esquadrao de 5 (Exp. Nv.%d · %d%% acerto em delegacao)" % [bento_exp, bento_chance],
			"line": line_cabo,
			"hint": "Como Cabo voce tem Formacoes [Z/X/C], Olhar de General [V] e delegacao de tarefas para Bento!",
		}

	if last_result == "defeat":
		return {
			"name": "JOVEM BENTO",
			"role": "Recruta da Coroa do Planalto",
			"line": "'Aquele choque cobrou caro dessa vez... Mas ainda estamos vivos. Treina no boneco, testa outra arma no arsenal se precisar quebrar os escudos deles e vamos voltar com a guarda mais firme.'",
			"hint": "Trocar entre Espada e Escudo, Alabarda ou Montante no acampamento e livre e cada arma guarda sua Maestria.",
		}

	if last_result == "basic_victory":
		return {
			"name": "JOVEM BENTO",
			"role": "Recruta da Coroa do Planalto",
			"line": "'Seguramos a linha e o reforco chegou! O comando elogiou, mas disse que para subir a Cabo a gente precisa realizar um Feito Extraordinario — derrubar o Alferes Gaspar ou queimar as carrocas de Valerio.'",
			"hint": "Faca o Feito Extraordinario na 1.1 ou 1.2 para conquistar a patente de Cabo (Esquadrao de 5)!",
		}

	return {
		"name": "JOVEM BENTO",
		"role": "Recruta da Coroa do Planalto",
		"line": "'Primeiro choque de verdade no Vau Seco... Se o cerco apertar la na frente, grita [R] que eu e os rapazes fechamos contigo na hora. Qual arma voce vai levar para o rio?'",
		"hint": "Escolha sua arma no Arsenal, faca 1 preparo no acampamento e marche quando estiver pronto.",
	}


static func _build_helena_dialogue(
	rank_id: String,
	rank_order: int,
	selected_battle: String,
	specialization: String,
	avail_cp: int,
	completed: bool
) -> Dictionary:
	var battle := get_battle(selected_battle)
	var cap := get_capitania(str(battle.get("enemy_faction", "sertao_vermelho")))
	var cap_name := str(cap.get("name", "Liga do Sertao Vermelho"))
	var cap_emblem := str(cap.get("emblem", "Carcara"))
	var boss := str(battle.get("boss_name", "Alferes Gaspar"))

	var role := "Cronista & Estrategista da Coroa do Planalto"
	if completed:
		return {
			"name": "CRONISTA HELENA",
			"role": "Cronista-Mor do Planalto Unificado",
			"line": "'Selo fechado em cera dourada: de Soldado Raso no Vau Seco a Grande General que derrubou a Coroa de Ferro. Todas as seis Capitanias do Brasil Medieval agora reconhecem o estandarte do Gaviao-Real!'",
			"hint": "Todas as 7 batalhas e 6 Capitanias estao abertas no Mapa de Guerra para novas estrategias e maestria de armas.",
		}

	var spec_note := ""
	if specialization == "strategist":
		spec_note = " Sua doutrina de Estrategista (Leitura de Brecha) faz seus mapas valerem por mil espadas."
	elif specialization == "instinctive":
		spec_note = " Sua chama Instintiva (Grito da Virada) arrasta tropas inteiras da beira do panico para a vitoria."

	var line := ""
	var hint := ""
	match selected_battle:
		"1.1":
			line = "'A %s ergue o estandarte do %s sobre nossa fronteira. %s busca gloria em duelo aberto — derrota-lo na frente dos soldados quebrara o orgulho deles e chamara atencao do Conselho.'" % [cap_name, cap_emblem, boss]
			hint = "6 Capitanias disputam o Brasil Medieval. Venca batalhas para ganhar Fama e Pontos de Comando."
		"1.2":
			line = "'Diferente de Gaspar, %s pertence a ala calculista da %s. Ele recusa duelos e esconde suprimentos na mata sob chuva. Sem as carrocas de flechas, a ofensiva deles na colina perde o folego.'" % [boss, cap_name]
			hint = "Vencer 1.1 ou 1.2 desbloqueia o climax do Ato I: A Passagem da Colina Vermelha (1.3)."
		"1.3":
			line = "'O Conselho da Coroa vigia a Colina Vermelha. %s segura o topo para o General Dom Lourenco. Se voce conquistar aquele estandarte em combate extraordinario, tera credito para receber uma Companhia de 100 homens e montaria!'" % boss
			hint = "Subir a Capitao (100) libera Cavalo [H], Plano Pre-Batalha e Especializacoes de Comando!"
		"2.1":
			line = "'A queda da Colina despertou o %s (%s). %s jamais oferece duelo limpo: sua doutrina e a guerra de atrito atras de muralhas pesadas na neblina.%s'" % [cap_name, cap_emblem, boss, spec_note]
			hint = "A Confederacao das Aguas observa dos rios. Ajuste seu Plano Pre-Batalha antes de entrar na Serra Negra."
		"2.2":
			line = "'A %s (%s) transformou a floresta em cemiterio de exercitos. %s usa falsos duelos para atrair comandantes enquanto seus capitaes atacam pelos flancos.%s'" % [cap_name, cap_emblem, boss, spec_note]
			hint = "Destruir os 3 postos de emboscada reduz a pressao dos flancos antes do confronto final com Dona Catarina."
		"2.3":
			line = "'A %s (%s) enfim abandonou a neutralidade e fechou a travessia do Rio Dourado. %s e um almirante calculista: usa a varzea de lama para travar cargas e chama sua guarda assim que sente pressao.%s'" % [cap_name, cap_emblem, boss, spec_note]
			hint = "Cruze pelos 2 vaus firmes (Oeste/Leste), incendeie as 2 barcacas e use [G] Foco de Esquadrao para romper a guarda!"
		_:
			line = "'Enfim diante do %s (%s). %s combina cavalaria pesada e Aura de Fama propria — e o apice da guerra civil. Quem vencer hoje escreve o destino de todas as seis Capitanias.%s'" % [cap_name, cap_emblem, boss, spec_note]
			hint = "Batalha Final do Ato III! Revise seu Plano Pre-Batalha, Pontos de Comando e Maestria da arma."

	if avail_cp > 0 and rank_order >= 1:
		hint = "Voce tem %d Ponto(s) de Comando livre(s)! Invista em Estrategista ou Instintivo antes de marchar." % avail_cp
	elif rank_id == "capitao" and specialization == "":
		hint = "Como Capitao, ao acumular 2 talentos no mesmo ramo voce libera a Especializacao Suprema!"

	return {
		"name": "CRONISTA HELENA",
		"role": role,
		"line": line,
		"hint": hint,
	}


# ============================================================================
# ROTEIROS CINEMATOGRAFICOS 3D (PROLOGO, ABERTURAS, ENTRADAS DE CHEFES E EPILOGO)
# ============================================================================

const PROLOGUE_CUTSCENE: Dictionary = {
	"id": "prologue",
	"banner_kicker": "PROLOGO · ANO 14 DA GUERRA DAS CAPITANIAS",
	"banner_title": "COROA DO PLANALTO",
	"beats": [
		{
			"duration": 5.4,
			"cam_mode": "camp_vista",
			"speaker": "CRONISTA HELENA",
			"speaker_role": "Cronista da Coroa do Planalto",
			"speaker_color": Color(0.96, 0.84, 0.44, 1.0),
			"text": "Quando o Pacto das Seis Capitanias ruiu, o Brasil Medieval mergulhou em ferro e cinzas. A Liga do Sertao Vermelho ja acendeu suas fogueiras na margem norte do Vau Seco.",
			"sfx": "fort_horn",
			"title_card": {
				"kicker": "BRASIL MEDIEVAL · GUERRA CIVIL DAS SEIS CAPITANIAS",
				"name": "COROA DO PLANALTO",
				"subtitle": "Das margens enlameadas do Vau Seco ate o trono de ferro da Costa Alta",
				"accent": Color(0.96, 0.82, 0.36, 1.0),
			},
		},
		{
			"duration": 4.8,
			"cam_mode": "camp_teodoro",
			"speaker": "SARGENTO TEODORO",
			"speaker_role": "Veterano da Primeira Linha",
			"speaker_color": Color(0.46, 0.82, 1.0, 1.0),
			"text": "Escutem bem, recrutas! Ninguem aqui nasceu nobre nem montado em cavalo de ouro. Hoje voce entra na agua rasa como Soldado Raso — e so a lamina decide quem sai vivo.",
			"sfx": "drum",
		},
		{
			"duration": 4.4,
			"cam_mode": "camp_bento",
			"speaker": "JOVEM BENTO",
			"speaker_role": "Companheiro de Pelotao",
			"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
			"text": "Se a parede deles tentar nos esmagar no barro, eu seguro teu flanco! Dizem que quem derruba um oficial inimigo em duelo sobe de patente ali mesmo, na frente do exercito...",
			"sfx": "ui_equip",
		},
		{
			"duration": 4.6,
			"cam_mode": "camp_hero_orbit",
			"speaker": "CRONISTA HELENA",
			"speaker_role": "A Ascensao do Gaviao-Real",
			"speaker_color": Color(0.96, 0.84, 0.44, 1.0),
			"text": "Escolha sua arma, prepare o pelotao e marche. De Soldado Raso a Grande General, cada cicatriz e cada duelo vai gravar o seu nome na historia do Planalto.",
			"hero_anim": "cheer",
			"sfx": "morale",
		},
	],
}

const BATTLE_OPENING_CUTSCENES: Dictionary = {
	"1.1": {
		"beats": [
			{
				"duration": 4.2,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato I · O Choque do Vau Seco",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "Amanhece no Vau Seco. A Liga do Sertao Vermelho trancou a travessia com escudos pesados e arqueiros no alto da chapada.",
				"sfx": "horn",
				"title_card": {
					"kicker": "ATO I · BATALHA 1.1",
					"name": "O CHOQUE DO VAU SECO",
					"subtitle": "Coroa do Planalto  vs.  Liga do Sertao Vermelho",
					"accent": Color(0.86, 0.34, 0.22, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "SARGENTO TEODORO",
				"speaker_role": "Linha de Frente da Coroa",
				"speaker_color": Color(0.46, 0.84, 1.0, 1.0),
				"text": "Firmeza nos pes! Evitem a lama funda, quebrem os escudos com golpe forte [E] e nao deixem os batedores pegarem suas costas!",
				"hero_anim": "cheer",
				"sfx": "shield_wall",
			},
		],
	},
	"1.2": {
		"beats": [
			{
				"duration": 4.2,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato I · Emboscada na Trilha do Barro",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "Sob chuva cerrada, a mata fechada ao redor da trilha silenciou de repente. Duas carrocas de flechas da Liga alimentam emboscadores escondidos nas clareiras.",
				"sfx": "horn",
				"title_card": {
					"kicker": "ATO I · BATALHA 1.2",
					"name": "EMBOSCADA NA TRILHA DO BARRO",
					"subtitle": "Chuva Cerrada · Capitao Valerio aguarda no bloqueio norte",
					"accent": Color(0.86, 0.42, 0.20, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "BENTO",
				"speaker_role": "Esquadrao de Flanco",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "O Capitao Valerio nao luta limpo — ele se esconde atras de escudos e manda flecha de todo lado. Vamos achar aquelas carrocas na mata e incendiar tudo!",
				"hero_anim": "cheer",
				"sfx": "shield_wall",
			},
		],
	},
	"1.3": {
		"beats": [
			{
				"duration": 4.4,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Climax do Ato I · Colina Vermelha",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "O sol vermelho arde sobre a Colina Vermelha. La no cume, sob chuva de flechas e paliçadas, tremula o Estandarte do Carcara.",
				"sfx": "fort_horn",
				"title_card": {
					"kicker": "ATO I (CLIMAX) · BATALHA 1.3",
					"name": "A PASSAGEM DA COLINA VERMELHA",
					"subtitle": "Tome o Estandarte do Cume e conquiste sua Companhia de 100",
					"accent": Color(0.96, 0.38, 0.20, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "SARGENTO TEODORO",
				"speaker_role": "Vanguarda do Assalto",
				"speaker_color": Color(0.46, 0.84, 1.0, 1.0),
				"text": "Quem dominar aquele cume decide a fronteira inteira! Escudos erguidos na subida — hoje voce conquista o comando de cem homens!",
				"hero_anim": "cheer",
				"sfx": "morale",
			},
		],
	},
	"2.1": {
		"beats": [
			{
				"duration": 4.4,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato II · Desfiladeiro da Neblina",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "A neblina gelada da Serra Negra engole o desfiladeiro. Duas muralhas de escudos pesados bloqueiam o passo de pedra antes do Portao do Bastiao.",
				"sfx": "fort_horn",
				"title_card": {
					"kicker": "ATO II · BATALHA 2.1",
					"name": "O DESFILADEIRO DA NEBLINA",
					"subtitle": "Coroa do Planalto  vs.  Bastiao da Serra Negra",
					"accent": Color(0.56, 0.72, 0.82, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Comandante da Ala",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Marechal Severino nunca cede no choque frontal. Use formacoes, flanco e Olhar de General para abrir a primeira brecha na parede de ferro!",
				"hero_anim": "cheer",
				"sfx": "shield_wall",
			},
		],
	},
	"2.2": {
		"beats": [
			{
				"duration": 4.4,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato II · Cerco da Onca na Mata",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "Temporal fechado sobre a floresta profunda. Tres postos ocultos da Irmandade da Mata Fechada cercam a coluna sob o olhar silencioso de Dona Catarina.",
				"sfx": "horn",
				"title_card": {
					"kicker": "ATO II · BATALHA 2.2",
					"name": "O CERCO DA ONCA NA MATA",
					"subtitle": "Coroa do Planalto  vs.  Irmandade da Mata Fechada",
					"accent": Color(0.28, 0.78, 0.44, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Ala da Floresta",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Nao confie em silencio nessa mata! Vamos queimar os tres postos de emboscada antes que a Onca feche a armadilha sobre nos!",
				"hero_anim": "cheer",
				"sfx": "drum",
			},
		],
	},
	"2.3": {
		"beats": [
			{
				"duration": 4.6,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato II (Climax) · O Rio Dourado",
				"speaker_color": Color(0.96, 0.82, 0.38, 1.0),
				"text": "As aguas turquesa da Confederacao fecham a estrada para o litoral. Duas barcacas de suprimento abastecem os lanceiros de margem sob o estandarte do Jacare de Ouro.",
				"sfx": "horn",
				"title_card": {
					"kicker": "ATO II (CLIMAX) · BATALHA 2.3",
					"name": "A TRAVESSIA DO RIO DOURADO",
					"subtitle": "Coroa do Planalto  vs.  Confederacao das Aguas",
					"accent": Color(0.18, 0.78, 0.80, 1.0),
				},
			},
			{
				"duration": 3.8,
				"cam_mode": "hero_front",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Ala da Travessia",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "A lama no centro trava ate cavalo! Passe pelos dois vaus de pedra firme, incendeie as barcacas e aperte [G] quando quiser que o esquadrao feche no mesmo alvo!",
				"hero_anim": "cheer",
				"sfx": "drum",
			},
		],
	},
	"3.1": {
		"beats": [
			{
				"duration": 4.8,
				"cam_mode": "battle_vista",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "Ato III (Final) · A Coroa de Ferro",
				"speaker_color": Color(0.96, 0.84, 0.44, 1.0),
				"text": "Enfim diante da Cidadela da Costa Alta. Todas as Capitanias observam das colinas enquanto o Exercito da Coroa encara a hoste roxo-imperial pela ultima vez.",
				"sfx": "fort_horn",
				"title_card": {
					"kicker": "ATO III (FINAL) · BATALHA 3.1",
					"name": "A BATALHA DA COROA DE FERRO",
					"subtitle": "O confronto decisivo pela unificacao do Brasil Medieval",
					"accent": Color(0.74, 0.38, 0.96, 1.0),
				},
			},
			{
				"duration": 4.0,
				"cam_mode": "hero_front",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Braco Direito do Comando",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "De Soldado Raso na lama do Vau Seco ate os portoes do Imperio! Erga o estandarte do Gaviao-Real — hoje nos terminamos esta guerra!",
				"hero_anim": "cheer",
				"sfx": "morale",
			},
		],
	},
}

const BOSS_INTRO_CUTSCENES: Dictionary = {
	"alferes": {
		"boss_name": "ALFERES GASPAR",
		"boss_title": "PORTA-ESTANDARTE DA LIGA DO SERTAO VERMELHO",
		"archetype": "MARCIAL ORGULHOSO · CIRCULO DE DUELO",
		"faction_color": Color(0.86, 0.24, 0.18, 1.0),
		"accent_color": Color(0.98, 0.72, 0.24, 1.0),
		"burst_color": Color(1.0, 0.42, 0.16, 1.0),
		"shake": 0.85,
		"beats": [
			{
				"duration": 2.4,
				"cam_mode": "boss_low_push",
				"speaker": "ALFERES GASPAR",
				"speaker_role": "Liga do Sertao Vermelho · Carcara",
				"speaker_color": Color(1.0, 0.48, 0.28, 1.0),
				"text": "Afastem-se, caes covardes! Se a linha nao cedeu ainda, eu mesmo racho esse vau ao meio!",
				"boss_anim": "heavy",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.4,
				"cam_mode": "boss_orbit_card",
				"speaker": "ALFERES GASPAR",
				"speaker_role": "Porta-Estandarte da Liga",
				"speaker_color": Color(1.0, 0.48, 0.28, 1.0),
				"text": "Meu estandarte nunca recuou um palmo! Venha, recruta — prove se teu escudo aguenta o peso do Sertao Vermelho!",
				"boss_anim": "cheer",
				"sfx": "duel_horn",
				"show_boss_card": true,
			},
			{
				"duration": 2.1,
				"cam_mode": "hero_faceoff",
				"speaker": "SARGENTO TEODORO",
				"speaker_role": "Alerta de Combate",
				"speaker_color": Color(0.46, 0.84, 1.0, 1.0),
				"text": "Cuidado com a alabarda dele! Apare no brilho dourado [Dir/Shift] e esquive dos golpes vermelhos [Espaco]!",
				"hero_anim": "attack",
				"sfx": "ui_equip",
			},
		],
	},
	"captain_strategist": {
		"boss_name": "CAPITAO VALERIO",
		"boss_title": "MESTRE DE BATEDORES DA LIGA DO SERTAO",
		"archetype": "ESTRATEGISTA · RECUSA DUELO LIMPO",
		"faction_color": Color(0.84, 0.28, 0.16, 1.0),
		"accent_color": Color(0.94, 0.68, 0.26, 1.0),
		"burst_color": Color(1.0, 0.56, 0.18, 1.0),
		"shake": 0.65,
		"beats": [
			{
				"duration": 2.4,
				"cam_mode": "boss_low_push",
				"speaker": "CAPITAO VALERIO",
				"speaker_role": "Estrategista da Liga",
				"speaker_color": Color(1.0, 0.58, 0.28, 1.0),
				"text": "Batedores na mata, fechem a trilha! Escudeiros, formem muralha na minha frente — que a lama engula esses tolos!",
				"boss_anim": "heavy",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.4,
				"cam_mode": "boss_orbit_card",
				"speaker": "CAPITAO VALERIO",
				"speaker_role": "Mestre de Batedores",
				"speaker_color": Color(1.0, 0.58, 0.28, 1.0),
				"text": "Duelo honrado? Isso e teatro para cadaveres! Enquanto voce procura gloria, minhas flechas decidem a guerra!",
				"boss_anim": "attack",
				"sfx": "shield_wall",
				"show_boss_card": true,
			},
			{
				"duration": 2.0,
				"cam_mode": "hero_faceoff",
				"speaker": "BENTO",
				"speaker_role": "Leitura Tatica",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Ele recua atras dos escudeiros! Use [C] Pinca ou Golpe Forte [E] para quebrar a guarda e encurralar Valerio!",
				"hero_anim": "cheer",
				"sfx": "horn",
			},
		],
	},
	"captain_duarte": {
		"boss_name": "CAPITAO DUARTE",
		"boss_title": "LANCA DO CUME · GUARDA DE DOM LOURENCO",
		"archetype": "MARCIAL ORGULHOSO · DUELO NO CUME",
		"faction_color": Color(0.90, 0.22, 0.16, 1.0),
		"accent_color": Color(1.0, 0.78, 0.24, 1.0),
		"burst_color": Color(1.0, 0.46, 0.16, 1.0),
		"shake": 0.90,
		"beats": [
			{
				"duration": 2.5,
				"cam_mode": "boss_low_push",
				"speaker": "CAPITAO DUARTE",
				"speaker_role": "Liga do Sertao Vermelho · Cume",
				"speaker_color": Color(1.0, 0.46, 0.24, 1.0),
				"text": "Enfim alguem da Coroa teve folego para escalar a Colina Vermelha! Abram a roda ao redor do Estandarte!",
				"boss_anim": "heavy",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.5,
				"cam_mode": "boss_orbit_card",
				"speaker": "CAPITAO DUARTE",
				"speaker_role": "Lanca do Topo",
				"speaker_color": Color(1.0, 0.46, 0.24, 1.0),
				"text": "Este cume e o altar dos guerreiros de verdade! Se quer o posto de Capitao de Cem, venha arrancar o Carcara das minhas maos!",
				"boss_anim": "cheer",
				"sfx": "duel_horn",
				"show_boss_card": true,
			},
			{
				"duration": 2.1,
				"cam_mode": "hero_faceoff",
				"speaker": "BENTO",
				"speaker_role": "Protetor do Duelo",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Eu seguro os guardas se tentarem invadir o circulo! Derrube Duarte e tome o Estandarte do Topo!",
				"hero_anim": "attack",
				"sfx": "ui_equip",
			},
		],
	},
	"marechal_severino": {
		"boss_name": "MARECHAL SEVERINO",
		"boss_title": "MARTELO DO BASTIAO DA SERRA NEGRA",
		"archetype": "ESTRATEGISTA FRIO · MURALHA IMPENETRAVEL",
		"faction_color": Color(0.46, 0.54, 0.62, 1.0),
		"accent_color": Color(0.52, 0.78, 0.56, 1.0),
		"burst_color": Color(0.72, 0.86, 0.98, 1.0),
		"shake": 0.95,
		"beats": [
			{
				"duration": 2.6,
				"cam_mode": "boss_low_push",
				"speaker": "MARECHAL SEVERINO",
				"speaker_role": "Bastiao da Serra Negra · Lobo-Guara",
				"speaker_color": Color(0.76, 0.88, 0.96, 1.0),
				"text": "Escudos travados! Nenhuma carga atravessou a Serra Negra em quarenta anos, e nao sera a Coroa quem quebrara a pedra!",
				"boss_anim": "heavy",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.5,
				"cam_mode": "boss_orbit_card",
				"speaker": "MARECHAL SEVERINO",
				"speaker_role": "Martelo da Serra Negra",
				"speaker_color": Color(0.76, 0.88, 0.96, 1.0),
				"text": "A Coroa manda carne jovem contra aco velho. Na minha neblina, fama nao atravessa dois metros de muralha!",
				"boss_anim": "attack_alt",
				"sfx": "shield_wall",
				"show_boss_card": true,
			},
			{
				"duration": 2.1,
				"cam_mode": "hero_faceoff",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Analise do Desfiladeiro",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Cuidado com o impacto sismico dele! Quebre a guarda dos escudeiros primeiro e feche em pinca sobre Severino!",
				"hero_anim": "cheer",
				"sfx": "fort_horn",
			},
		],
	},
	"dona_catarina": {
		"boss_name": "DONA CATARINA DA MATA",
		"boss_title": "SENHORA DA IRMANDADE DA MATA FECHADA",
		"archetype": "EMBOSCADORA · FALSO DUELO LETAL",
		"faction_color": Color(0.18, 0.58, 0.34, 1.0),
		"accent_color": Color(0.42, 0.96, 0.56, 1.0),
		"burst_color": Color(0.28, 0.96, 0.48, 1.0),
		"shake": 0.78,
		"beats": [
			{
				"duration": 2.4,
				"cam_mode": "boss_low_push",
				"speaker": "DONA CATARINA DA MATA",
				"speaker_role": "Irmandade da Mata Fechada · Onca-Pintada",
				"speaker_color": Color(0.42, 0.96, 0.58, 1.0),
				"text": "Marcham barulhentos demais para quem entrou na casa da Onca... Cada arvore aqui tem olhos e lamina.",
				"boss_anim": "attack",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.5,
				"cam_mode": "boss_orbit_card",
				"speaker": "DONA CATARINA DA MATA",
				"speaker_role": "Senhora da Onca-Pintada",
				"speaker_color": Color(0.42, 0.96, 0.58, 1.0),
				"text": "A onca nao ruge antes do bote, comandante. Venha cruzar aco comigo na chuva... se conseguir ouvir meus capitaes chegando!",
				"boss_anim": "heavy",
				"sfx": "duel_horn",
				"show_boss_card": true,
			},
			{
				"duration": 2.0,
				"cam_mode": "hero_faceoff",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Alerta de Emboscada",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Ela e rapida e finta sem parar! Nao de as costas para a mata quando o duelo abrir!",
				"hero_anim": "attack",
				"sfx": "ui_equip",
			},
		],
	},
	"baltazar_aguas": {
		"boss_name": "ALMIRANTE BALTAZAR DAS AGUAS",
		"boss_title": "SENHOR DA CONFEDERACAO DAS AGUAS",
		"archetype": "CALCULISTA · GUARDA DO JACARE DE OURO",
		"faction_color": Color(0.14, 0.66, 0.70, 1.0),
		"accent_color": Color(0.96, 0.80, 0.30, 1.0),
		"burst_color": Color(0.24, 0.90, 0.92, 1.0),
		"shake": 0.84,
		"beats": [
			{
				"duration": 2.4,
				"cam_mode": "boss_low_push",
				"speaker": "BALTAZAR DAS AGUAS",
				"speaker_role": "Confederacao das Aguas · Jacare de Ouro",
				"speaker_color": Color(0.28, 0.92, 0.94, 1.0),
				"text": "Atravessaram meus vaus sob flecha e ainda respiram... Impressionante. Pena que o Rio Dourado cobra pedagio em sangue!",
				"boss_anim": "attack",
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 3.5,
				"cam_mode": "boss_orbit_card",
				"speaker": "BALTAZAR DAS AGUAS",
				"speaker_role": "Almirante do Jacare de Ouro",
				"speaker_color": Color(0.28, 0.92, 0.94, 1.0),
				"text": "Cada correnteza, cada barranco e cada lanca aqui foi calculada antes de voce nascer. Se quiser a passagem para a Costa Alta, tome da minha mao!",
				"boss_anim": "heavy",
				"sfx": "duel_horn",
				"show_boss_card": true,
			},
			{
				"duration": 2.1,
				"cam_mode": "hero_faceoff",
				"speaker": "TENENTE BENTO",
				"speaker_role": "Aviso de Margem",
				"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
				"text": "Cuidado com o alcance da alabarda dele! Leia a guarda nas 3 direcoes e use [G] para o esquadrao quebrar a escolta!",
				"hero_anim": "attack",
				"sfx": "ui_equip",
			},
		],
	},
	"dom_henrique": {
		"boss_name": "GRAO-GENERAL DOM HENRIQUE",
		"boss_title": "SOBERANO DA COROA DE FERRO · COSTA ALTA",
		"archetype": "LENDARIO A CAVALO · AURA DE FAMA SUPREMA",
		"faction_color": Color(0.58, 0.24, 0.78, 1.0),
		"accent_color": Color(0.98, 0.84, 0.36, 1.0),
		"burst_color": Color(0.84, 0.42, 1.0, 1.0),
		"shake": 1.15,
		"beats": [
			{
				"duration": 2.8,
				"cam_mode": "boss_low_push",
				"speaker": "GRAO-GENERAL DOM HENRIQUE",
				"speaker_role": "Imperio da Costa Alta · Coroa de Ferro",
				"speaker_color": Color(0.88, 0.58, 1.0, 1.0),
				"text": "Afastem a guarda! Eu mesmo vou medir o aco de quem saiu da lama do Vau Seco e ousou bater nos portoes do meu Imperio!",
				"boss_anim": "heavy",
				"sfx": "horse_mount",
				"burst": true,
			},
			{
				"duration": 3.8,
				"cam_mode": "boss_orbit_card",
				"speaker": "GRAO-GENERAL DOM HENRIQUE",
				"speaker_role": "Soberano da Coroa de Ferro",
				"speaker_color": Color(0.88, 0.58, 1.0, 1.0),
				"text": "De Soldado Raso a comandante de exercitos... Impressionante! Mas sob este ceu so ha espaco para UM Grande General!",
				"boss_anim": "cheer",
				"sfx": "boss_sting",
				"show_boss_card": true,
			},
			{
				"duration": 2.3,
				"cam_mode": "hero_faceoff",
				"speaker": "CRONISTA HELENA",
				"speaker_role": "O Choque Final do Planalto",
				"speaker_color": Color(0.98, 0.86, 0.44, 1.0),
				"text": "Todo o Brasil Medieval prende a respiracao! Monte seu cavalo [H] ou firme a guarda — derrube Dom Henrique e sele a paz!",
				"hero_anim": "cheer",
				"sfx": "fort_horn",
			},
		],
	},
}

const EPILOGUE_CUTSCENE: Dictionary = {
	"id": "epilogue",
	"beats": [
		{
			"duration": 4.6,
			"cam_mode": "epilogue_orbit",
			"speaker": "CRONISTA HELENA",
			"speaker_role": "Epilogo · A Queda da Coroa de Ferro",
			"speaker_color": Color(0.98, 0.86, 0.44, 1.0),
			"text": "Quando o estandarte roxo-imperial tombou diante da Fortaleza e Dom Henrique baixou a lamina, um silencio raro desceu sobre a planicie — seguido pelo rugido de milhares de vozes!",
			"hero_anim": "cheer",
			"sfx": "victory_fanfare",
			"title_card": {
				"kicker": "CAMPANHA CONCLUIDA · BRASIL MEDIEVAL UNIFICADO",
				"name": "GRANDE GENERAL DO PLANALTO",
				"subtitle": "O estandarte do Gaviao-Real tremula sobre todas as Seis Capitanias",
				"accent": Color(0.98, 0.84, 0.34, 1.0),
			},
		},
		{
			"duration": 4.4,
			"cam_mode": "hero_front",
			"speaker": "GENERAL-ADJUNTO BENTO",
			"speaker_role": "Do Vau Seco ate a Gloria",
			"speaker_color": Color(0.42, 0.94, 0.92, 1.0),
			"text": "Nos conseguimos! De recrutas tremendo na agua rasa do Vau Seco ate derrubar o Imperio da Costa Alta! O Planalto inteiro conhece o seu nome agora!",
			"hero_anim": "cheer",
			"sfx": "morale",
		},
	],
}


static func get_prologue_cutscene() -> Dictionary:
	return PROLOGUE_CUTSCENE


static func get_battle_opening_cutscene(battle_id: String) -> Dictionary:
	return BATTLE_OPENING_CUTSCENES.get(battle_id, BATTLE_OPENING_CUTSCENES["1.1"])


static func get_boss_intro_cutscene(boss_role: String) -> Dictionary:
	return BOSS_INTRO_CUTSCENES.get(boss_role, {})


static func get_epilogue_cutscene() -> Dictionary:
	return EPILOGUE_CUTSCENE
