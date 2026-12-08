# Abderrahman El Ouali — Portfolio

Site portfolio statique (HTML / CSS / JavaScript natif) publié avec GitHub Pages : <https://elouali-code.github.io/elouali.github.io>

## Structure

```text
.
├── index.html                 # point d'entrée GitHub Pages (redirige vers pages/index.html)
├── 404.html
├── pages/
│   ├── index.html             # accueil
│   ├── about.html             # à propos
│   ├── experiences.html       # parcours
│   ├── articles.html          # publications
│   ├── projects-hub.html      # catalogue des projets
│   ├── projects-data.html     # catégorie Data & IA
│   ├── projects-archi.html    # catégorie Architecture IT
│   ├── projects-dev.html      # catégorie DevOps & Dev
│   └── projects/              # études de cas (project-template.html = modèle)
├── assets/
│   ├── css/site.css           # design system unique (thèmes sombre / clair)
│   ├── js/site.js             # navigation, thème, animations, carrousels, formulaire
│   ├── images/
│   └── docs/                  # CV et articles PDF
└── tools/partials.ps1         # injecte en-tête, pied de page et ressources communes
```

## En-tête, menu et pied de page

Ils sont identiques sur toutes les pages et générés par `tools/partials.ps1`, entre des marqueurs :

```html
<!-- @assets --><!-- /@assets -->        dans <head>
<!-- @header:projects --><!-- /@header -->  home | about | experience | projects | articles
<!-- @footer --><!-- /@footer -->
```

Pour modifier le menu ou le pied de page : éditer `tools/partials.ps1`, puis lancer depuis la racine :

```powershell
powershell -ExecutionPolicy Bypass -File tools/partials.ps1
```

## Ajouter une étude de cas

1. Copier `pages/projects/project-template.html` et remplir le contenu.
2. Ajouter une carte dans la page catégorie (`projects-data.html`, `projects-archi.html` ou `projects-dev.html`) et mettre à jour les compteurs des onglets.
3. Ajouter l'URL dans `sitemap.xml`.

## Développement local

Aucun build requis :

```bash
python -m http.server 8000
```

puis ouvrir <http://localhost:8000>.

## Licence

Voir `LICENSE.txt`.
