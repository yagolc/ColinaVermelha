# Documento Vivo de Design (GDD) — Brasil Medieval Tático

> **Protótipo atual:** `A Passagem da Colina Vermelha` (Godot 4)  
> **Última atualização:** 27/12/2026  
> **Status geral:** **GDD Base Completo (5/5 blocos fechados)** — pronto para detalhamento fino (Skills, Capitanias, Atos) ou atualização do protótipo no Godot

---

## 1. Identidade, Gênero e Pilares (Fechado)

- **Inspiração principal:** *Kingdom* (sensação de guerra em larga escala, estratégia acontecendo ao vivo no campo e ascensão militar de baixo até o topo).
- **Gênero:** **Ação Tática em Tempo Real** (*Action-RTS* híbrido — luta direta em 3D servindo à estratégia da batalha).
- **Ambientação:** **Brasil Medieval** (nomes brasileiros/lusófonos, referências e identidade visual próprias; sem nomes chineses).
- **Plataforma e motor:** **PC nativo** em **Godot 4** (sem restrições de navegador; foco em escala com `MultiMesh` e terreno artesanal).

### Filtro dos 8 Tipos de Diversão (MDA / Marc LeBlanc)

| Papel | Tipo de diversão | Regra prática no design |
| :--- | :--- | :--- |
| **Foco principal** | **Fantasia** | Subir na hierarquia de **Soldado Raso** até **General**, sentindo a mudança real de responsabilidade |
| **Foco principal** | **Desafio** | Ler o relevo, escolher a formação certa sob pressão e vencer duelos de oficiais |
| **Foco principal** | **Sensação** | Peso físico da carga, flechas batendo no escudo, tambores, poeira e câmera lenta do Olhar de General |
| **Tempero leve** | **Expressão** | Moldar a tropa por escolhas em missões secundárias (ex.: defesa de escudo vs. força de ataque) |
| **Tempero leve** | **Narrativa** | Clima militar, ordens no campo e rivalidade com generais inimigos, sem longas cutscenes |
| **Fora do escopo** | **Submissão** | Proibido virar "esmagar um botão no automático"; ignorar formação ou flechas precisa punir |
| **Fora do escopo** | **Descoberta** | Arenas táticas desenhadas à mão com objetivos claros, sem exploração livre de mundo aberto |
| **Fora do escopo** | **Companheirismo** | Experiência solo focada no seu comando |

---

## 2. Escada de Patentes e Responsabilidade (Em refinamento)

As campanhas são **desenhadas à mão** (não procedurais) e mudam o papel tático do jogador conforme a patente:

| Patente | Controle na batalha | Responsabilidade principal | Destrava no gameplay |
| :--- | :--- | :--- | :--- |
| **1. Soldado Raso (Recruta)** | Só o seu guerreiro | Obedecer às ordens do sargento aliado e sobreviver na linha de frente | Combate base, esquiva, leitura de flechas e noção do caos |
| **2. Cabo (Esquadrão de 5)** | Você + 4 soldados | Missões cirúrgicas no flanco (furar barricada, derrubar alferes/arqueiros) | Formações (`1/2/3`) e **Olhar de General** |
| **3. Capitão de Companhia (100)** | Ala tática (~20–30 visíveis) | Segurar ou virar um setor inteiro (tomar colina, frear cavalaria) | Comandos de setor, tenente auxiliar e carga com terreno alto |
| **4. Mestre de Campo / Coronel (1.000)** | Força independente de impacto | Escolher qual frente atacar primeiro para romper impasses ou cercar | Múltiplos subgrupos / manobras combinadas *(a definir)* |
| **5. General** | Exército inteiro | Definir o plano da batalha, reagir a emboscadas e derrotar o Grande General rival | Visão de batalha completa e ordens de alas *(a definir)* |

**Decisões de transição de patente:**
- **Promoção por Mérito Extraordinário (nunca automática):** cumprir apenas o objetivo básico garante a vitória e leva você para a próxima batalha **na mesma patente**. Você só sobe de patente ao realizar **feitos extraordinários ao vivo na batalha** (cumprir objetivos secundários arriscados no meio do caos, virar um setor perdido ou vencer duelos "acima da sua liga").
- **Exigência crescente por patente:** o que gera promoção numa patente baixa vira apenas "obrigação básica" na patente seguinte. Como consequência, **a mesma batalha da campanha muda de responsabilidade conforme a patente com que o jogador chega nela**.

| Salto de Patente | Cumprir o Básico (mantém patente) | Feito Extraordinário (destaque para subir de patente) |
| :--- | :--- | :--- |
| **Soldado Raso -> Cabo (5)** | Sobreviver na linha e cumprir a ordem do sargento | Derrubar um oficial/Alferes inimigo sozinho ou reagrupar o pelotão após a queda do sargento |
| **Cabo (5) -> Capitão (100)** | Cumprir missão de flanco sem perder o grupo | Vencer um duelo difícil contra um Capitão rival ou quebrar uma posição fortificada com apenas 5 homens |
| **Capitão (100) -> Mestre de Campo (1.000)** | Segurar sua ala conforme o plano | Virar uma ala inteira quase perdida, salvar outro comandante cercado ou derrubar um General de Vanguarda |
| **Mestre de Campo (1.000) -> General** | Executar seu setor na guerra grande | Destruir o plano mestre do inimigo ou vencer um Grande General rival em batalha decisiva |

- A partir das patentes maiores (100, 1.000 e General), o jogador **pode se envolver menos na luta direta** se preferir comandar à distância, mas entrar no front gera um **bônus forte de presença/moral** que escala conforme a sua **Fama**.
- **Montaria (cavalo)** é desbloqueada em patentes altas, ampliando mobilidade para cruzar o campo entre setores e liderar cargas.

---

## 3. Combate do Jogador — Armas, Defesa e Duelos (Fechado — Base)

### 3.1 Arsenal e Árvore de Habilidades
- **3 Estilos de Arma selecionáveis** (cada um com alcance, cadência e papel tático distintos):
  1. **Espada e Escudo:** equilíbrio entre defesa firme, mobilidade e duelos seguros.
  2. **Alabarda / Lança longa:** controle de espaço, varredura de linha e alcance contra cavalaria.
  3. **Espadão / Montante pesado:** alto impacto, quebra de escudos e empurrão em massa.
- **Progressão de habilidades (*skills*):** cada estilo possui desenvolvimento próprio de técnicas e golpes especiais que evoluem ao longo da campanha (não é apenas troca cosmética de arma).

### 3.2 Defesa e Ritmo do Combate
- **Tríade defensiva:** **Bloqueio + Aparar Perfeito (*Parry*) + Esquiva**.
- Segurar o bloqueio reduz ou absorve golpes comuns; apertar no tempo certo executa um **aparar perfeito** com faísca, quebra a postura do inimigo e abre contra-ataque (reforçando os pilares **Desafio** e **Sensação**).
- A esquiva cobre ataques pesados/não bloqueáveis, posicionamento no meio da multidão e chuva de flechas.

### 3.3 Sistema Dinâmico de Duelos contra Oficiais e Generais
O duelo não segue uma regra rígida única; ele reage à **personalidade do inimigo** e ao **estado da batalha**:
- **General Honrado / Marcial (Círculo de Duelo):** confia na própria força e chama o duelo aberto; os soldados ao redor formam uma roda assistindo ao confronto.
- **General Estrategista / Covarde (Recusa Duelo):** não tem coragem ou habilidade para encarar o jogador no mano a mano; fica protegido atrás da linha e ordena que suas tropas segurem você (exigindo quebra tática da formação dele para alcançá-lo).
- **Interrupção Bilateral de Duelos:**
  - Se um general inimigo começar a perder, seus guardas ou capitães podem **quebrar a honra e invadir o duelo** para salvá-lo.
  - O jogador também pode ter o duelo interrompido tanto por **capitães inimigos** (emboscada/interferência) quanto por **oficiais aliados** (intervindo para proteger o jogador em apuros ou barrar invasores na roda).

### 3.4 Árvores de *Skills* das 3 Armas (Maestria Independente + Ímpeto e Cooldown)
- **Troca livre no acampamento com maestria própria:** o jogador pode alternar entre os 3 estilos antes de cada batalha (adaptando-se ao terreno e ao inimigo), mas **cada estilo evolui separadamente pelo uso** — exigir prática com a arma para liberar técnicas mais altas.
- **Ativação por dupla trava (Ímpeto + Cooldown):** usar uma *Skill* consome **Ímpeto/Fogo** (gerado acertando golpes, *Parries* e derrubando oficiais) **e** respeita um **tempo de recarga (*cooldown*)** individual, evitando spam com barra cheia e impedindo uso gratuito sem lutar.

| Estilo de Arma | Papel na guerra | 3 *Skills* Ativas (progridem por Maestria) | Passiva de Maestria |
| :--- | :--- | :--- | :--- |
| **Espada e Escudo** | Duelista técnico e âncora da linha | **1. Encontrão de Escudo:** empurra e quebra a guarda.<br>**2. Estocada de Brecha:** avanço rápido letal logo após aparar.<br>**3. Bastilha de Ferro:** por segundos, cada *Parry* solta onda de impacto que derruba quem cerca. | **Mestre do Aparar:** janela de *Parry* maior; aparar perfeito recupera fôlego e sobe a moral dos aliados próximos. |
| **Alabarda / Lança Longa** | Controle de multidão, alcance e combate montado | **1. Varredura em Arco:** golpe amplo que limpa a infantaria em volta.<br>**2. Lança Fincada:** trava cavalaria em carga e freia investida de chefe.<br>**3. Turbilhão da Vanguarda:** investida giratória para rasgar linhas (ainda mais forte a cavalo). | **Alcance Dominante:** acertar com a ponta da haste dá dano extra e interrompe ataques antes do inimigo encostar. |
| **Montante (Espadão)** | Quebra de escudos e terror na moral | **1. Quebra-Muralha:** golpe vertical pesado que estilhaça escudos e formações.<br>**2. Corte da Tempestade:** golpe carregado que arremessa soldados longe.<br>**3. Peso do General:** impacto esmagador que treme o chão e derruba a moral rival em volta. | **Fúria Inabalável:** golpes pesados não são interrompidos por ataques fracos e abates causam choque de medo nos rivais. |

---

## 4. Comando de Tropa, Formações, Fama e Olhar de General (Fechado — Base)

### 4.1 Tipos de Tropas + Tenentes
- O exército é composto por **tipos de tropas distintos** (ex.: Infantaria/Escudeiros, Lanceiros, Arqueiros, Cavalaria) combinados com **Tenentes** (como o Tenente Bento), que podem receber ordens independentes para segurar ou atacar setores do mapa.
- Em patentes menores (**Cabo de 5**), você luta colado no seu grupo. Em patentes maiores (**100, 1.000 e General**), você escolhe dinamicamente entre **comandar com mais segurança à distância** ou **entrar pessoalmente no combate**.

### 4.2 Fama e Aura de Presença no Front
- Conforme o jogador vence batalhas, duelos e manobras marcantes, sua **Fama** cresce pelo reino.
- Quando você decide descer pessoalmente para a linha de frente, sua **presença concede um bônus forte** (moral, ímpeto e resistência) às tropas próximas, e a força desse bônus escala diretamente com a sua **Fama** (criando o dilema tático real entre segurança no comando vs. virar a maré com a própria presença).

### 4.3 Plano Pré-Batalha + Olhar de General Limitado
- **Antes da batalha (Mesa Tática):** nas patentes com comando, o jogador define o posicionamento e o plano inicial das suas tropas e tenentes no mapa.
- **Durante a batalha:** o **Olhar de General** (câmera tática elevada em câmera lenta) tem **uso limitado**, garantindo que ajustar o plano no meio do caos seja uma decisão valiosa e sob pressão, nunca uma pausa infinita.

### 4.4 Formações, Estilos de Comando e Montaria
- **Base tática de formações:** **Cunha de Carga** (fura linha e arqueiros; fraca nos flancos), **Muralha de Escudos** (segura flechas e cavalaria; vulnerável a carga concentrada) e **Pinça / Flanco** (devasta tropas travadas; vulnerável a interceptação).
- **Dois caminhos de comando (Estrategista vs. Instintivo — Híbrido com Trava de Especialização):**
  - **Camadas iniciais/intermediárias (abertas):** o jogador pode **misturar pontos entre os dois ramos**, combinando leitura tática básica com impacto no front.
  - **Ponto de Especialização (trava no topo):** ao cruzar o limiar avançado em um dos ramos, o jogador **fecha especialização** nele, liberando as habilidades supremas daquele caminho e **travando o topo do ramo oposto** (garantindo identidade de general e rejogabilidade).

| Ramo de Comando | Camada Inicial/Intermediária (misturável) | Especialização Suprema (trava o topo do oposto) |
| :--- | :--- | :--- |
| **Estrategista** | **Treino de Oficiais** (reduz erro de Tenentes novatos em tarefas delegadas) + **Manobra Coordenada** (troca de formação rápida com bônus defensivo) | **Mesa Expandida** (emboscadas em mata, armadilhas de terreno e planos em 2 etapas) + **Leitura de Brecha** (Olhar de General revela a rota e o ponto fraco do General rival) |
| **Instintivo** | **Imã de Veteranos** (Fama sobe mais rápido e atrai recrutas melhores) + **Marcha Bruta** (menor penalidade em lama, chuva e neblina) | **Faro de Fogo** (brechas decisivas brilham ao vivo no campo sem gastar Olhar de General) + **Grito da Virada** (reagrupa na hora esquadrão em pânico e dispara carga explosiva com a aura de Fama) |

- **Montaria (Cavalo):** liberada em patentes altas para cruzar o campo rapidamente entre alas, comandar com visão elevada e liderar cargas de cavalaria.

---

## 5. Moral ("Fogo da Batalha"), Terreno e IA Inimiga (Fechado — Base)

### 5.1 Sistema de Moral e Quebra de Esquadrão
- **Gatilhos de moral:** derrubar porta-estandartes (Alferes), flanquear tropas travadas, vencer duelos de oficiais e a **aura de Fama** do comandante na linha de frente inflamam o *Fogo da Batalha* aliado e drenam a moral inimiga.
- **Fuga em pânico com chance de reagrupar:** quando a moral de um esquadrão chega a zero, ele entra em pânico e começa a recuar em desordem. Um oficial próximo (usando grito de guerra) ou a chegada de um comandante de alta **Fama** ainda consegue reagrupar o grupo antes que saiam definitivamente do campo.
- **Consequência tática bilateral:** para o jogador, significa poder salvar uma ala em colapso se chegar a tempo; contra o inimigo, exige perseguir ou derrubar o oficial rival para impedir que um esquadrão quebrado volte à luta.

### 5.2 Terreno e Clima Tático (Todos os 4 pilares ativos)
- **Colinas e Desfiladeiros:** terreno alto multiplica o impacto de cargas descendentes e o alcance dos arqueiros; passagens estreitas permitem que poucos segurem exércitos maiores.
- **Matas fechadas e Emboscadas:** escondem pelotões inteiros da linha de visão inimiga (e da sua) até o momento da emboscada ou reconhecimento com batedores.
- **Rios, Vaus e Lama:** reduzem drasticamente a velocidade e o impacto da cavalaria e deixam tropas em travessia vulneráveis a arqueiros e lanceiros na outra margem.
- **Clima tático (Chuva, Neblina, Vento):** chuva deixa o solo pesado e enfraquece flechas/fogo; neblina encobre movimentações inteiras de tropas; vento altera alcance e precisão de projéteis.

### 5.3 IA dos Generais Inimigos
- **Reação ao vivo por personalidade:** cada general inimigo possui um arquétipo tático definido (ex.: marcial/agressivo, defensivo/metódico, emboscador/ardiloso), alinhado diretamente ao seu comportamento em duelos (Seção 3.3).
- Em vez de seguir apenas um roteiro fixo, a IA lê o estado das alas ao vivo e reorganiza reservas, contra-ataques ou recuos quando você rompe um flanco ou ameaça o quartel-general dele.

---

## 6. Progressão, Acampamento, Baixas e Derrota (Fechado — Base)

### 6.1 Peso Real de Baixas e Veteranos
- **Soldados comuns vs. Veteranos:** tropas perdidas podem ser repostas recrutando novos soldados no acampamento, mas os recém-chegados entram como **novatos** (perdendo o nível de veterania construído em batalhas anteriores).
- **Tenentes em risco real:** oficiais aliados (como o Tenente Bento) podem sair **gravemente feridos** (ficando fora das próximas batalhas em recuperação) ou até **morrer permanentemente**, criando impacto direto no campo e no acampamento.

### 6.2 Queda do Jogador: Sistema Híbrido (Recuo Ferido + Checkpoint Limitado + Plano)
- **Recuo ferido com chances limitadas:** quando o jogador cai em combate, aliados o retiram da linha de frente. Você pode retomar a partir de um **checkpoint** da batalha, mas com **número limitado de tentativas**, consumindo um **item/suprimento de cura** ou o atendimento do **médico da unidade** e voltando à luta **enfraquecido/ferido**.
- **Fim das tentativas:** esgotadas as chances de atendimento médico naquela batalha (ou se o jogador escolher recuar), ocorre a derrota tática, com **consequência na campanha/Fama** e opção de voltar ao **Plano Pré-Batalha** para repensar toda a estratégia.

### 6.3 Acampamento Evolutivo por Patente + Delegação com Risco
- **Base enxuta que cresce com você:** entre batalhas, o acampamento concentra missões secundárias de preparo, evolução de *skills* de arma e comando (Estrategista/Instintivo), gestão de tropas/médico e conversa rápida com Tenentes.
- **Responsabilidade escalonada por patente:** como **Soldado Raso / Cabo de 5**, o acampamento é direto e focado em você e no seu esquadrão; ao subir para **100, 1.000 e General**, novas responsabilidades entram (recrutamento, organização de alas, suprimentos médicos, missões paralelas).
- **Delegação para Tenentes (com risco real):** o jogador pode **delegar tarefas do acampamento e de preparo aos seus Tenentes** para não microgerenciar tudo. Porém, **Tenentes inexperientes podem falhar ou tomar decisões ruins** (ex.: recrutar tropas fracas, desperdiçar suprimento, errar o preparo ou falhar numa tarefa secundária), valorizando o treinamento, a escolha certa de cada oficial e o peso de perder um Tenente veterano.

---

## 7. Campanhas, Mundo e Identidade Brasil Medieval (Fechado — Base)

### 7.1 Conflito Central: Capitanias / Reinos Rivais em Guerra Civil
- Um grande território brasileiro medieval dividido em **5 a 7 domínios/capitanias rivais** (no espírito dos Estados Combatentes de *Kingdom*), lutando pela unificação das terras.
- Cada domínio possui **cor de estandarte, bioma predominante, doutrina militar e generais próprios** (com personalidades e comportamentos de duelo distintos).

### 7.2 Estrutura: Campanha Longa por Atos (10+ batalhas desenhadas à mão)
- Em vez de pular de patente a cada única fase, a jornada é dividida em **Atos com múltiplas batalhas artesanais por patente** (Recruta -> Cabo de 5 -> Capitão de 100 -> Mestre de Campo de 1.000 -> General).
- Esse ritmo dá respiro para:
  - Evoluir de verdade as **Skills dos 3 estilos de arma** e os caminhos **Estrategista vs. Instintivo**.
  - Construir **Fama**, formar **Veteranos**, treinar **Tenentes** e sentir o peso real de baixas e delegações no acampamento.
  - Explorar os diferentes biomas e climas brasileiros (Mata fechada, Serra/Desfiladeiro, Sertão, Rios/Vaus e fortalezas/capitais).

### 7.3 Direção Visual e Performance (Baixa Fantasia Épica + LOD Low-Poly)
- **Identidade visual:** **Baixa Fantasia Épica** no estilo *Kingdom* adaptado ao Brasil Medieval — armaduras de couro curtido, aço escurecido e tecidos marcantes, estandartes simbólicos (ex.: onça, gavião, sol do sertão), oficiais com silhueta forte e **aura visual marcante no Fogo da Batalha** e na presença de alta Fama.
- **Estratégia técnica de escala no Godot 4 (LOD híbrido):**
  - **Em foco / curta distância:** herói, Tenentes, Generais e soldados engajados perto da câmera com maior nível de detalhe visual e animações expressivas.
  - **Distante do foco do jogador:** batalhões ao longe simplificam automaticamente para **Low-Poly estilizado** (combinado com `MultiMesh` e níveis de detalhe/LOD), mantendo leitura limpa das formações e centenas de guerreiros rodando leve.

### 7.4 As 6 Capitanias / Reinos Rivais e Grandes Generais

| Capitania / Reino | Cor e Estandarte | Bioma e Clima | Doutrina Militar | Líder / Oficiais e Perfil de Duelo |
| :--- | :--- | :--- | :--- | :--- |
| **1. Coroa do Planalto** *(Reino do jogador)* | Azul-cobalto e Ouro (**Gavião-Real**) | Colinas de terra roxa e chuvas de verão | Infantaria versátil de escudos e lanças | Jogador inicia aqui como Soldado Raso ao lado do **Tenente Bento** |
| **2. Liga do Sertão Vermelho** *(1º rival)* | Vermelho-barro e Ocre (**Carcará**) | Chapadas, desfiladeiros e vento seco | Arqueiros de chapada + cavalaria leve de flanco | **General Dom Lourenço** (+ Cap. Duarte e Alferes Gaspar): **Marcial Orgulhoso** (abre Círculo de Duelo) |
| **3. Bastião da Serra Negra** | Cinza-ferro e Musgo (**Lobo-Guará**) | Serras estreitas e **neblina densa** | Muralhas pesadas de escudos e infantaria de montante/alabarda | **Marechal Severino**: **Estrategista Frio** (recusa duelo limpo e tranca o herói atrás de escudos) |
| **4. Irmandade da Mata Fechada** | Verde-mata e Preto (**Onça-Pintada**) | Floresta densa e **chuva pesada** | Tropas leves ocultas na mata, pinças e emboscadas | **Dona Catarina da Mata**: **Emboscadora** (aceita cruzar lâminas para atrair e manda capitães interromperem o duelo) |
| **5. Confederação das Águas** | Turquesa e Dourado (**Jacaré de Ouro**) | Rios largos, vaus e **lama** (trava cavalaria) | Lanceiros de margem + arqueiros protegidos atrás do rio | **Baltazar das Águas**: **Calculista** (usa o terreno para isolar tropas e aciona a guarda se começar a perder) |
| **6. Império da Costa Alta** *(Rival final)* | Roxo-imperial e Branco (**Coroa de Ferro**) | Planícies costeiras e fortalezas de pedra | Exército completo de elite (cavalaria pesada + besteiros + guarda) | **Grão-General Dom Henrique**: **Lendário Marcial** (luta a cavalo com aura própria de Fama e exige duelo épico) |

- **Escalada da Guerra Civil:** a campanha começa na fronteira contra a **Liga do Sertão Vermelho** (onde entra a batalha da *Colina Vermelha*) e culmina no choque em larga escala contra o **Império da Costa Alta**.
- **Alianças e traições de campanha (padrão enxuto):** viradas diplomáticas (como tréguas temporárias ou coalizões contra o jogador quando sua Fama cresce) acontecem como eventos narrativos entre Atos, sem menus pesados de diplomacia.

### 7.5 Desenho do Ato 1: Fronteira do Sertão Vermelho (3 Batalhas Artesanais)

Cada batalha tem um **Objetivo Básico** (vitória mantendo a patente) e **Feitos Extraordinários no meio da guerra** (alto risco para conquistar destaque e promoção antecipada):

| Batalha | Papel base | Objetivo Básico (mantém patente) | Feitos Extraordinários ao vivo (para subir de patente) |
| :--- | :--- | :--- | :--- |
| **1.1 O Choque do Vau Seco** | **Soldado Raso** (solo) | Sobreviver à carga inicial sob o Sargento Teodoro e segurar a margem até o reforço aliado chegar | Quando o Sargento cai na emboscada do **Alferes Gaspar**, encarar e derrotar Gaspar (duelo difícil para um recruta) e reagrupar os 4 sobreviventes (incluindo o jovem **Bento**) -> **Promoção a Cabo (5)** |
| **1.2 Emboscada na Trilha do Barro** | **Soldado Raso** *(se não subiu)* ou **Cabo (5)** | Ajudar a romper a emboscada na mata e escoltar a linha principal pela trilha | Invadir a mata fechada para caçar o **Capitão estrategista** que recusa duelo, derrubar seus batedores e queimar as carroças de flecha antes que fujam -> **Destaque forte / Promoção** |
| **1.3 A Passagem da Colina Vermelha** | **Cabo (5)** *(ou ainda Soldado Raso, em papel subordinado)* | Ajudar a segurar o flanco enquanto o exército aliado pressiona a colina | Romper a linha sob chuva de flechas, aceitar o **Círculo de Duelo contra o Capitão Duarte** (mesmo com tentativa de interrupção inimiga barrada por Bento) e tomar o estandarte do topo -> **Promoção a Capitão de 100** (abrindo Bento como Tenente, delegação e cavalo no Ato 2) |

**Nomes já adotados no protótipo:**
- **Aliados:** Tenente Bento.
- **Inimigos:** Alferes Gaspar (porta-estandarte), Capitão Duarte (chefe da Colina Vermelha), General Dom Lourenço (vanguarda).

---

## 8. Como Todas as Mecânicas se Conectam (Ciclo Completo)

```mermaid
flowchart TD
  A["Acampamento (evolui com a Patente)"] --> B["Preparo: Missão Secundária, Skills, Tropas e Médico"]
  B --> C{"Delegar tarefas a Tenentes?"}
  C -- "Tenente experiente" --> D["Bônus de preparo sem microgestão"]
  C -- "Tenente novato" --> E["Risco de erro no preparo"]
  D --> F["Mesa Tática: Plano Pré-Batalha"]
  E --> F
  F --> G["Batalha em Terreno e Clima Táticos"]
  G --> H["Combate (3 Armas + Parry + Skills) + Ordens / Tenentes + Olhar Limitado"]
  H --> I["Duelos Dinâmicos (Círculo, Recusa ou Interrupção Bilateral)"]
  H --> J["Moral: Fuga em Pânico com Chance de Reagrupar + Aura de Fama"]
  H --> K{"Jogador caiu?"}
  K -- "Tem carga médica" --> L["Recuo Ferido -> Retoma no Checkpoint mais fraco"]
  L --> H
  K -- "Sem carga médica" --> M["Derrota: Consequência na Campanha ou Novo Plano"]
  I --> N{"Vitória: Fez Feito Extraordinário?"}
  J --> N
  N -- "Só objetivo básico" --> O["Avança para próxima batalha na mesma Patente"]
  N -- "Destaque / Duelo acima da liga" --> P["Sobe de Patente + Salto de Fama + Novas Responsabilidades"]
  O --> A
  P --> A
```

---

## 9. Registro de Decisões (Changelog)

| Data | Decisão | Motivo |
| :--- | :--- | :--- |
| 27/12/2026 | Gênero **Action-RTS híbrido** inspirado em *Kingdom* | Luta direta em 3D servindo à estratégia em tempo real |
| 27/12/2026 | Campanhas **desenhadas à mão** por patente (não procedurais) | Garantir relevo tático marcante e mudança real de responsabilidade |
| 27/12/2026 | Projeto **PC nativo em Godot 4** (saindo do navegador) | Permitir escala real de exércitos, relevo amplo e iteração rápida |
| 27/12/2026 | Tema e nomes em **Brasil Medieval** | Substituir nomes chineses por identidade brasileira própria |
| 27/12/2026 | Pilares MDA: **Fantasia, Desafio e Sensação** (fora: Submissão, Descoberta, Companheirismo) | Evitar excesso de escopo e impedir combate no "piloto automático" |
| 27/12/2026 | Começar como **Soldado Raso (solo)** antes de virar chefe de 5 homens | Reforçar a fantasia de ascensão e ensinar o combate antes das formações |
| 27/12/2026 | **3 Estilos de arma** com desenvolvimento próprio de habilidades (*skills*) | Dar profundidade de combate e identidade tática sem inflar o arsenal |
| 27/12/2026 | Defesa baseada em **Bloqueio + Aparar Perfeito (*Parry*) + Esquiva** | Sustentar os pilares de Desafio e Sensação nos choques e duelos |
| 27/12/2026 | **Duelos dinâmicos por perfil de general** (Círculo, Recusa/Proteção por tropas e Interrupção bilateral por inimigos ou aliados) | Trazer imprevisibilidade, personalidade aos chefes e senso de guerra viva |
| 27/12/2026 | Comando em patentes altas com **tipos de tropas + Tenentes**, podendo atuar menos no front, mas com **bônus de presença escalado pela Fama** | Criar o dilema real de General: comandar de longe vs. arriscar a vida no front para inflamar o exército |
| 27/12/2026 | **Plano pré-batalha + Olhar de General limitado** durante o combate | Valorizar estratégia antes do choque e manter tensão durante a luta |
| 27/12/2026 | **Caminhos Estrategista vs. Instintivo** + **Cavalo em patentes altas** | Diferenciar estilos de liderança e reforçar a progressão de escala |
| 27/12/2026 | Quebra de moral causa **fuga em pânico com chance de reagrupar** (por grito de guerra ou presença de Fama) | Criar viradas dramáticas e valorizar oficiais e perseguição tática |
| 27/12/2026 | Terreno e ambiente completos: **Colinas/Desfiladeiros, Matas/Emboscadas, Rios/Lama e Clima Tático** | Fazer o mapa do Brasil Medieval ditar a estratégia em cada campanha |
| 27/12/2026 | IA dos Generais com **reação ao vivo por personalidade** | Integrar o comportamento tático do chefe ao seu perfil de duelo |
| 27/12/2026 | Baixas com **peso real** (veteranos perdidos voltam como novatos; Tenentes se ferem ou morrem) | Dar valor emocional e estratégico a cada soldado e oficial formado |
| 27/12/2026 | Queda do jogador híbrida: **recuo ferido com chances limitadas em checkpoint** (gastando suprimento/médico e voltando mais fraco), derrota ou retorno ao Plano Pré-Batalha | Unir tensão de sobrevivência, utilidade do médico e justiça em batalhas maiores |
| 27/12/2026 | **Acampamento que evolui com a patente** + opção de **delegar tarefas a Tenentes com risco de erro** se forem inexperientes | Refletir a subida de cargo sem forçar microgestão chata e dar peso real à experiência dos oficiais |
| 27/12/2026 | Mundo em **Capitanias / Reinos Rivais em Guerra Civil** (estilo Estados Combatentes) | Dar diversidade de biomas, cores, doutrinas militares e generais marcantes |
| 27/12/2026 | **Campanha Longa por Atos (10+ batalhas artesanais)** com várias batalhas por patente | Dar tempo para evoluir Skills, Fama, Veteranos e Tenentes com peso real |
| 27/12/2026 | Visual **Baixa Fantasia Épica** (pegada *Kingdom* no Brasil) com **LOD Low-Poly estilizado** para soldados distantes do foco | Equilibrar impacto cinematográfico nos duelos com performance de grandes exércitos no Godot 4 |
| 27/12/2026 | **Troca livre entre os 3 estilos de arma** no acampamento, com **maestria independente** por arma | Permitir adaptação tática ao inimigo/terreno recompensando o treino de cada estilo |
| 27/12/2026 | **Estrategista vs. Instintivo misturáveis no início**, com **trava de especialização** no topo do ramo escolhido | Dar versatilidade no começo e identidade forte de Grande General no fim da campanha |
| 27/12/2026 | *Skills* ativas com **dupla trava (Ímpeto + Cooldown)** | Recompensar luta agressiva/Parry sem permitir spam de habilidades |
| 27/12/2026 | Definidas as **6 Capitanias do Brasil Medieval** e os **5 Grandes Generais** com biomas, doutrinas e perfis de duelo próprios | Amarrar todos os terrenos, climas, armas e duelos a um mapa coerente de guerra civil |
| 27/12/2026 | **Promoção apenas por Mérito Extraordinário** (nunca automática; fazer só o básico avança na mesma patente e a exigência cresce a cada posto) | Recompensar ousadia tática e duelos "impossíveis", fazendo a mesma campanha mudar conforme a patente alcançada |
| 27/12/2026 | Desenho do **Ato 1 (Fronteira do Sertão Vermelho)** com 3 batalhas artesanais separando Objetivo Básico vs. Feitos Extraordinários | Estruturar a curva de Soldado Raso até Capitão de 100 conectando com a Colina Vermelha |
