# Coroa do Planalto

Jogo 3D de ação tática em tempo real em um Brasil medieval, desenvolvido em **Godot Engine 4.7** (Forward Plus / Vulkan).

## Destaques
- **Campanha tática em 3 Atos** com progressão de patente, acampamento, armas e duelos contra oficiais e generais.
- **Sistema de combate híbrido:** combate livre em 3ª pessoa contra tropas comuns + **Modo Duelo estilo For Honor** (guarda em 3 direções com mouse, bloqueio e Parry direcional, Finta e Quebra de Guarda) ao travar mira (`[Q]`) ou entrar em Círculo de Duelo.
- **Câmera próxima sobre o ombro** com painel lateral compacto do esquadrão e **Olhar de General (`[V]`)** para visão tática aérea.
- **Comando de tropas e montaria:** ordens de formação (`[Z]`, `[X]`, `[C]`, `[R]`) e combate montado (`[H]`).

## Como rodar
1. Instale o **Godot Engine 4.7+** (versão padrão / GDScript).
2. Abra o Godot e importe o arquivo `project.godot` desta pasta.
3. Pressione **F5** para jogar (no Windows, também é possível usar `jogar.bat` se o Godot 4.7.2 estiver em `C:\Godot\`).

## Controles principais
- **Movimento:** `W A S D` | **Esquiva:** `Espaço` / `Shift`
- **Combate livre:** Botão Esquerdo (leve), `E` (forte), Botão Direito (defesa/parry)
- **Modo Duelo (`Q`):** mova o mouse para alinhar a guarda (Esquerda / Cima / Direita), `E` ou Botão Direito no clarão para **Parry**, `F` ou Botão do Meio para **Quebra / Contra-Quebra de Guarda**, Botão Direito durante ataque forte para **Finta**
- **Tropa e montaria:** `Z / X / C / R` (formações), `V` (Olhar de General), `H` (montar/desmontar)

## Estrutura do projeto
- `scenes/` — Cena principal (`main.tscn`)
- `scripts/` — Lógica de combate, câmera, IA, campanha, cutscenes, áudio sintetizado e HUD
- `assets/` — Modelos 3D `.glb` (CC0) e texturas
- `GDD.md` — Documento de design do jogo
- `LICENSES.md` — Créditos e licenças dos modelos 3D CC0 utilizados
