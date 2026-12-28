# Como Trocar Modelos 3D — Coroa do Planalto

Todos os modelos 3D do projeto sao arquivos **`.glb` (glTF 2.0 binario autocontido, com texturas embutidas)** organizados em `res://assets/models/` e registrados em `res://scripts/asset_catalog.gd`.

Voce pode substituir qualquer modelo por um modelo proprio (feito no Blender, Blockbench, Meshy, Tripo, etc.) **sem alterar nenhum script de gameplay**.

---

## 1. Mapa de Pastas

```
assets/models/
├── characters/          # Personagens com esqueleto/animacoes e montarias
│   ├── knight.glb       # Heroi, Sargento Teodoro, Veteranos, Soldados de Escudo
│   ├── barbarian.glb    # Pesados, Montante, Alferes Gaspar, Brutos
│   ├── rogue.glb        # Bento, Batedores, Emboscadores, Dona Catarina
│   ├── rogue_hooded.glb # Arqueiros / Besteiros
│   ├── mage.glb         # Capitaes Estrategistas / Cronista / Oficiais
│   └── horse.glb        # Cavalo de guerra / montaria
│
├── weapons/             # Armas e escudos modulares
│   ├── sword.glb        # Espada de 1 mao
│   ├── shield.glb       # Escudo heraldico (Coroa do Planalto)
│   ├── shield_round.glb # Escudo redondo (Liga do Sertao Vermelho)
│   ├── greatsword.glb   # Montante (espada de 2 maos)
│   ├── halberd.glb      # Alabarda / Machado de haste (2 maos)
│   ├── bow.glb          # Besta / Arco de 2 maos
│   └── dagger.glb       # Adaga de batedor
│
├── environment/         # Vegetacao do Cerrado/Mata, rochas e fortificacoes
│   ├── tree_cerrado.glb # Arvore copa larga (Cerrado/Planalto)
│   ├── tree_autumn.glb  # Arvore folhagem ocre-dourada (Cerrado seco)
│   ├── tree_mata.glb    # Arvore de copa densa (Mata ciliar / Trilha do Barro)
│   ├── tree_pine.glb    # Pinheiro / Araucaria de planalto
│   ├── rock_large.glb   # Rocha grande / afloramento de pedra
│   ├── rock_small.glb   # Pedra menor / detalhe de terreno
│   ├── fort_wall.glb    # Muralha de pedra reta
│   ├── fort_gate.glb    # Portao fortificado
│   ├── fort_tower.glb   # Torre de vigia
│   └── palisade.glb     # Palicada de madeira
│
└── camp/                # Acampamento evolutivo e props medievais
    ├── tent.glb         # Tenda militar de campanha
    ├── wagon.glb        # Carroca / carrinho de suprimentos
    ├── market_stall.glb # Tenda/bancada coberta (medica/suprimentos)
    ├── campfire_logs.glb# Lenha empilhada da fogueira
    ├── table.glb        # Mesa tatica longa decorada
    ├── barrel.glb       # Barril de madeira reforcado
    ├── crate.glb        # Caixas de suprimentos empilhadas
    ├── banner.glb       # Estandarte em mastro (Azul — Coroa do Planalto)
    ├── banner_enemy.glb # Estandarte em mastro (Vermelho — Sertao Vermelho)
    ├── banner_wall.glb  # Estandarte heraldico suspenso
    ├── weapon_rack.glb  # Suporte de armas
    ├── training_target.glb # Alvo de treino
    ├── torch.glb        # Tocha acesa
    └── chest.glb        # Bau de suprimentos/tesouro
```

---

## 2. Troca Rapida (Substituir o Mesmo Arquivo)

1. Exporte seu modelo do Blender como **glTF 2.0 Binary (`.glb`)** com:
   - **Y-Up** ativado (padrao do exportador glTF do Blender)
   - **Texturas embutidas** (formato `.glb` unico, sem `.png` externo solto)
   - **Origem nos pes / base** (`Y = 0` no chao)
2. Substitua o arquivo desejado mantendo o **mesmo nome** (por exemplo, troque `assets/models/characters/knight.glb`).
3. Ao abrir o projeto no Godot 4.7, o editor reimporta automaticamente o novo `.glb`.

---

## 3. Ajustar Escala, Rotacao, Altura e Animacoes

Abra `scripts/asset_catalog.gd` e ajuste a entrada correspondente em `const MODELS`:

```gdscript
"char_knight": {
	"path": "res://assets/models/characters/knight.glb",
	"scale": 0.86,       # Ajuste para ~1.85m de altura final no jogo
	"rot_y_deg": 180.0,  # 180.0 se o modelo encara +Z no Blender; 0.0 se ja encara -Z
	"y_offset": 0.0,     # Compensa se a base do modelo nao estiver em Y = 0
	"source": "Meu Modelo Custom",
	"anim_map": {
		"idle": "Idle",
		"walk": "Walking_A",
		"run": "Running_A",
		"attack": "1H_Melee_Attack_Slice_Diagonal",
		"heavy": "1H_Melee_Attack_Stab",
		"block": "Blocking",
		"hit": "Hit_A",
		"death": "Death_A",
	},
},
```

### Dicas importantes
- **Direcao frontal do jogo:** O Godot 4 e todas as unidades de *Coroa do Planalto* encaram **`-Z`**. Se seu novo personagem aparecer de costas, mude `rot_y_deg` entre `180.0` e `0.0`.
- **Nomes de animacao:** Basta mapear as chaves logicas (`idle`, `walk`, `run`, `attack`, `heavy`, `block`, `hit`, `death`) para os nomes exatos dos clipes dentro do seu `.glb`.
- **Armas na mao (KayKit):** Os modelos KayKit possuem ossos `handslot.r` e `handslot.l` e armas embutidas alternadas via `AssetCatalog.configure_character_loadout(...)`. Em modelos customizados sem esses nos, a funcao simplesmente ignora os nomes ausentes sem erro.

---

## 4. Fallback Automatico (Seguranca)

Se qualquer `.glb` for removido, renomeado ou estiver temporariamente indisponivel:
- `AssetCatalog.has_model(id)` retorna `false`.
- `AssetCatalog.instantiate(id)` retorna `null` sem travar o jogo.
- Os sistemas visuais (`VisualFactory`, `VauTerrain`, `CampScene`) usam automaticamente a geometria procedural de fallback.
