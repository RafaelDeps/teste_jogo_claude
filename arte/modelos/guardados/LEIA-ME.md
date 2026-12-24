# Modelos de antes da redução de triângulos (009)

Os modelos detalhados, aprovados antes de 24/12/2026, estão inteiros no commit `483061a`. Não ficam copiados aqui para não dobrar o
tamanho do projeto.

- Voltar um lutador, com as pinturas (trocar `capoeirista` pelo nome dele):

```bash
git checkout 483061a -- 'arte/modelos/lutadores/capoeirista*.glb' 'arte/texturas/lutadores/capoeirista_*.png'
```

- Voltar as feras: `git checkout 483061a -- arte/modelos/efeitos/feras.glb`
- Voltar um mapa (trocar `parque`): `git checkout 483061a -- arte/modelos/mapas/parque.glb`

Depois de voltar, importar: `godot --headless --path . --import`. O limite em `testes/visao/test_peso.gd` vai acusar quem voltou.
