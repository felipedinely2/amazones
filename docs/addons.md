# Addons: Jolt Physics e Terrain3D

## Jolt Physics

A partir do Godot 4.4, o Jolt vem integrado ao motor. Neste projeto ele já está
selecionado em `project.godot`:

```ini
[physics]
3d/physics_engine="Jolt Physics"
```

Se você estiver em uma versão anterior do Godot 4, instale o addon
**Godot Jolt** pela Asset Library (ou pelo repositório godot-jolt/godot-jolt)
e selecione "Jolt Physics" em Project Settings → Physics → 3D.

## Terrain3D

1. Baixe o Terrain3D (TokisanGames/Terrain3D) pela Asset Library do Godot
   ou pelo GitHub Releases.
2. Extraia a pasta `addons/terrain_3d` para dentro deste projeto.
3. Ative em Project Settings → Plugins → Terrain3D.
4. Crie um nó `Terrain3D` na cena principal e importe o heightmap das margens
   (ver `docs/roadmap.md`, etapa do mapa real).

> Os binários dos addons não ficam neste repositório — cada desenvolvedor
> instala pela Asset Library, e o `.gitignore` mantém o repo leve.
