# Terrain3D no Barco Amazonês

O plugin já está instalado e ativado no editor (AssetLib → Terrain3D →
Project Settings → Plugins → Enable).

## Estado atual

O mundo inicial é gerado por código (`scripts/world_builder.gd`): água,
margens com mata, árvores e os cinco portos da rota. Isso permite testar a
navegação imediatamente, sem depender de arquivos binários de terreno.

## Próxima etapa: terreno real

1. Gerar o heightmap da rota Manaus → Belém a partir de dados de elevação
   abertos, com escala comprimida (ver `docs/roadmap.md`).
2. Adicionar um nó `Terrain3D` à cena principal.
3. Importar o heightmap no Terrain3D (Terrain3D → Import) e ajustar
   `region_size` / escala para o canal do rio ficar navegável.
4. Remover as margens geradas por código quando o terreno real entrar.
