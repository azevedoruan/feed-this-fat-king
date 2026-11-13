# Feed This Fat King!

Jogo de aventura top-down 2D feito em Godot. Você é o melhor caçador do reino e foi contratado para saciar a fome insaciável do Rei Gordo, caçando três criaturas místicas.

> **Status:** em desenvolvimento.

## Sobre o jogo

O jogador atravessa regiões do reino enfrentando animais selvagens e soldados de um império decadente, desviando de armadilhas e obstáculos. Cada região termina com a caça de uma fera mitológica, que deve ser entregue ao Rei no castelo para liberar a próxima fase.

- **Gênero:** action-adventure, perspectiva top-down
- **Arte:** desenhada à mão
- **Formato:** jogo finito, 5 fases (Bosque dos Ventos, Castelo, Penhascos Uivantes, Pico do Firmamento e Caverna da Angústia)
- **Armas:** espada e marreta; ferramentas consumíveis (bomba, besta e trap)

O design completo está no Mini GDD do projeto.

## Como jogar

Cada versão é disponibilizada como executável na aba **Releases** do repositório, junto da tag correspondente (por exemplo, `v0.0.1`). Baixe a versão desejada, extraia o arquivo se necessário e execute.

## Para desenvolvedores

**Requisitos:** [Godot 4.7](https://godotengine.org/download) (stable).

1. Clone o repositório.
2. Abra o Godot e importe o `project.godot` da raiz.
3. Aperte **F5** para rodar.

## Estrutura do projeto

```
res://
├── camera/        câmera
├── components/    componentes reutilizáveis (HealthComponent, Hurtbox, Hitbox)
├── enemies/       inimigos
├── HUD/           interface de jogo
├── levels/        fases e arenas de teste
├── player/        jogador e animações
├── shaders/       shaders
├── systems/       autoloads (Game, InputHandler)
└── weapons/       armas
```

## Equipe

| Integrante | Função |
|---|---|
| Felipe Martins | Programador A: jogador e UI |
| Lucas Ricieri | Programador B: mundo e entidades |
| Ruan Azevedo | Artista técnico |

Todos colaboram no game design.
