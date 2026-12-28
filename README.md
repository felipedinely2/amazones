# Amazones — Barco Amazonês

Viagem de barco pela Amazônia.

Simulador 3D de barco regional amazônico para PC, feito em **Godot 4** com
**Jolt Physics** (física do barco e colisões) e **Terrain3D** (terreno das margens).

## A ideia

Pilotar um barco regional — redes nos conveses, carga na proa, buzina e motor diesel —
pela rota real do Rio Amazonas: **Manaus → Itacoatiara → Parintins → Santarém → Belém**,
atracando nos portos, embarcando passageiros e cuidando do casco.

## Estado atual

Estrutura inicial do projeto (27/12/2026):

- `project.godot` — projeto Godot 4, física configurada para Jolt
- `scenes/main.tscn` — cena principal (rio, barco e câmera)
- `scripts/boat_controller.gd` — controle do barco (telégrafo de máquina e leme)
- `docs/addons.md` — como instalar Jolt Physics e Terrain3D
- `docs/roadmap.md` — plano de evolução, incluindo o mapa real da rota

## Controles (planejados)

| Tecla | Ação |
|---|---|
| W / S | Telégrafo de máquina (acelerar / reduzir e ré) |
| A / D | Leme (bombordo / estibordo) |
| H | Buzina |
| C | Trocar câmera (externa, comando, convés das redes, proa, aérea) |
