# Simulation Agents de la théorie "Out of Africa"

*Agents et SIG / M2 G2M / 2025-2026*

**Auteurs :** Djibril Soumare, Lucas Ravelonjaka

---

## 1. Introduction

Ce projet s'inscrit dans le cadre du cours Agents et SIG. L'objectif est de simuler la dispersion des humains modernes à la fin du Pléistocène, en se basant sur les travaux fondateurs de **Young & Bettinger (1995)** : *"Simulating the Global Human Expansion in the Late Pleistocene"*.

La théorie "Out of Africa" postule que l'homme moderne (*Homo sapiens*) est apparu en Afrique pour ensuite coloniser le reste du monde, remplaçant les populations archaïques. Pour tester la cohérence de cette hypothèse avec les données archéologiques, la modélisation informatique est un outil puissant.

Notre approche repose sur un **Modèle basé sur agents (ABM)** développé en langage Julia avec la librairie `Agents.jl`. Contrairement aux modèles mathématiques globaux, l'ABM permet de simuler le comportement individuel de groupes humains (micro-niveau) pour observer l'émergence de phénomènes migratoires globaux (macro-niveau), en tenant compte des contraintes géographiques et climatiques réelles.

---

## 2. Planification du projet

| Tâche | Description | Durée estimée |
|-------|-------------|---------------|
| **Analyse biblio.** | Lecture de l'article Young & Bettinger et prise en main d'Agents.jl | 01-20 décembre |
| **Environnement** | Traitement de la carte (masque binaire) et correction d'orientation | 20 déc. - 16 janvier |
| **Modèle simple** | Implémentation des agents "mobiles" et reproduction basique | 16-20 janvier |
| **Complexification** | Ajout du climat (latitude), mortalité et compétition (K) | 16-20 janvier |
| **Analyse** | Visualisation, réglage des paramètres et rédaction du rapport | 20-27 janvier |

![Diagramme de Gantt](gant_chart-1.jpg)

---

## 3. Conception et implémentation

La simulation repose sur trois piliers techniques : l'environnement géographique, l'agent et les règles d'évolution.

### 3.1. Bibliothèques utilisées

Le projet est réalisé en **Julia**, choisi pour sa rapidité de calcul nécessaire aux simulations ABM.

- **Agents.jl** : Framework principal pour la gestion des agents et de l'espace grille.
- **Images.jl / FileIO** : Pour charger la carte réelle de l'Afrique et la convertir en données exploitables.
- **CairoMakie** : Pour la visualisation et la génération des vidéos.

### 3.2. L'environnement (l'espace)

L'espace n'est pas une grille abstraite infinie, mais une représentation contrainte du Vieux Monde, où l'on est venu sélectionner le continent africain.

- **Méthode :** Nous importons une image satellite simplifiée (`africa_mask.png`).

![Masque géographique de l'Afrique](africa_mask.png)

- **Traitement :** L'image est convertie en une matrice booléenne (`land_mask`) de dimension 100x100.
  - `True` (Blanc) = Terre habitable (les agents peuvent s'y déplacer).
  - `False` (Noir) = Océan (zone interdite).
- **Correction technique :** Une inversion de l'axe vertical (`reverse(..., dims=2)`) a été nécessaire pour aligner le système de coordonnées de l'image avec celui de la grille d'Agents.jl.

![Matrice du masque](matrice_mask.png)

### 3.3. L'agent et ses règles

Chaque agent représente un groupe humain. Il possède une position (x, y) sur la grille. À chaque pas de temps ("tick"), l'agent exécute la logique suivante (inspirée de Young & Bettinger) :

1. **Mortalité (régulation de population) :**
   - Une mortalité de base (maladie/accident) est appliquée.
   - Une mortalité liée à la **compétition** est ajoutée : plus un agent a de voisins, plus son risque de décès augmente (simulation de la capacité de charge K et des conflits pour les ressources).

2. **Influence climatique (le gradient nord-sud) :**
   - La probabilité de naissance n'est pas uniforme. Elle dépend de la **latitude** (y).
   - Proche de l'équateur (Sud), la fertilité est maximale.
   - En montant vers le Nord (Europe/Asie), la fertilité diminue (facteur climatique < 1.0), simulant la difficulté d'adaptation aux climats froids.

3. **Action (reproduction ou migration) :**
   - Si l'agent survit, il tente de se reproduire dans une case voisine vide.
   - S'il ne se reproduit pas, il peut migrer (se déplacer) vers une case vide.

---

## 4. Résultats et interprétation

La simulation a été exécutée sur 1 000 itérations.

![Simulation Out of Africa](out_of_africa_final.gif)

### 4.1. La vague de dispersion

On observe clairement un front de colonisation ("Wave of Advance"). La population sature rapidement la zone de départ (Afrique de l'Est) avant de se répandre vers l'Ouest et le Nord. Cela valide le mécanisme de diffusion spatiale proposé par Young & Bettinger : une expansion locale continue qui crée un mouvement global.

![Simulation complexe](out_of_africa_complex.gif)

### 4.2. L'effet des goulets d'étranglement

La géographie joue un rôle crucial. Le passage vers l'Eurasie (la péninsule du Sinaï) agit comme un goulot d'étranglement. La population met du temps à "trouver" la sortie, ce qui ralentit la colonisation des autres continents par rapport au remplissage de l'Afrique.

### 4.3. Autorégulation et climat

Contrairement à un modèle simple où la carte finirait entièrement rouge (saturée), notre modèle complexe montre une population "vivante" :

- Les densités sont plus fortes au Sud (rouge vif) qu'au Nord (rouge clairsemé), respectant le gradient climatique implémenté.
- La population ne s'effondre pas mais ne s'étend pas à l'infini : elle atteint un équilibre dynamique grâce au paramètre de conflit (`conflict_penalty`), simulant de manière réaliste la capacité de charge des environnements.

---

## 5. Conclusion et perspectives

Ce projet a permis de reproduire les dynamiques fondamentales de la théorie "Out of Africa" à l'aide d'un système multi-agents. Nous avons réussi à intégrer des contraintes géographiques réelles (carte) et biologiques (compétition, climat) pour dépasser la simple diffusion aléatoire.

Le modèle montre que la géographie et le climat sont des facteurs déterminants dans la vitesse de colonisation humaine.

**Pistes d'amélioration (extensions possibles) :**

- Ajouter une deuxième population (ex: Néandertal) pour simuler la compétition inter-espèces.
- Intégrer la dérive génétique : donner un "génome" aux agents pour tracer leur lignée, comme le font Young & Bettinger.
- Permettre la traversée maritime sur de courtes distances (pour simuler la colonisation de l'Australie).

---

## Technologies

| Outil | Usage |
|-------|-------|
| **Julia** | Langage principal |
| **Agents.jl** | Framework de modélisation multi-agents |
| **CairoMakie** | Visualisation et génération de GIF/vidéo |
| **Images.jl / FileIO** | Traitement du masque géographique |
