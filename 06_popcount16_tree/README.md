# c6 · Popcount 16 bits en arbre

## Énoncé

**Logique combinatoire** · niveau 2/4 · module `popcount16`

Écris `popcount16` : entrée `x[15:0]`, sortie `n[4:0]` = nombre de bits à 1. Structure en arbre : paires, puis quartets, etc., pas une boucle qui accumule bit par bit.

Testbench exhaustif (65 536 valeurs) avec `$countones` comme modèle.

### Interface

| Port | Sens | Largeur | Rôle |
| --- | --- | --- | --- |
| x | entrée | 16 | mot à analyser |
| n | sortie | 5 | nombre de bits à 1 (0 à 16) |

### Comportement attendu

- Combinatoire.
- Structure en arbre : additionne les bits par paires (8 sommes de 2 bits), puis par quartets (4 sommes de 3 bits), puis par octets, puis le total.
- n a 5 bits car 16 ne tient pas sur 4 bits.

### Exemple

| x | n |
| --- | --- |
| 0x0000 | 0 |
| 0xF00F | 8 |
| 0x8001 | 2 |
| 0xFFFF | 16 |

### Le testbench doit vérifier

- Les 65 536 valeurs de x.
- Modèle : $countones(x).

> **Notion travaillée :** Arbre contre chaîne, croissance des largeurs.

## Progression

| Version | Tag Git | Date | Note | Problèmes | Nouveaux | Toujours présents | Corrigés |
|---|---|---|---|---|---|---|---|
| v1 | `c6-v1` | 29/12/2026 18:22 | 9.5/10 | 3 | 3 | 0 | 0 |
| v2 | `c6-v2` | 29/12/2026 18:26 | 8.5/10 | 3 | 1 | 2 | 1 |
| v3 | `c6-v3` | 30/12/2026 10:58 | 9.5/10 | 3 | 1 | 2 | 1 |

### v3 · `c6-v3` · 9.5/10

- **[toujours présent]** RTL, ligne 20 (mineur) : Les commentaires des niveaux 2 et 3 donnent encore la capacité du mot (0 à 7, 0 à 15) au lieu de la valeur maximale réellement atteinte, ce qui brouille la justification de la croissance des largeurs.
- **[toujours présent]** RTL, ligne 14 (mineur) : Plusieurs fautes de frappe subsistent dans les commentaires (l.14, 20, 25, 32, 33) et nuisent à la lisibilité lors d'une relecture.
- **[nouveau]** Testbench, ligne 37 (mineur) : Les formats d'affichage produisent des espaces parasites (largeur par défaut de %d, espace après le préfixe 0x), ce qui rend les lignes de log moins lisibles et moins faciles à filtrer.

Corrigé depuis v2 :

- ~~Le bilan de succès est émis avec une tâche de sévérité erreur : une simulation entièrement correcte apparaît comme un échec dans le log, et un outil de régression ne peut plus distinguer succès et échec.~~ **[corrigé]**

### v2 · `c6-v2` · 8.5/10

- **[toujours présent]** RTL, ligne 20 (mineur) : Les commentaires des niveaux 2 et 3 donnent encore la capacité du mot (0 à 7, 0 à 15) au lieu de la valeur maximale réellement atteinte, ce qui brouille la justification de la croissance des largeurs.
- **[toujours présent]** RTL, ligne 14 (mineur) : Plusieurs fautes de frappe subsistent dans les commentaires (l.14, 20, 25, 32, 33) et nuisent à la lisibilité lors d'une relecture.
- **[nouveau]** Testbench, ligne 54 (important) : Le bilan de succès est émis avec une tâche de sévérité erreur : une simulation entièrement correcte apparaît comme un échec dans le log, et un outil de régression ne peut plus distinguer succès et échec.

Corrigé depuis v1 :

- ~~En cas d'échec, le bilan passe par un simple affichage : la simulation se termine normalement et un outil de régression ne peut pas détecter l'échec automatiquement.~~ **[corrigé]**

### v1 · `c6-v1` · 9.5/10

- **[nouveau]** RTL, ligne 20 (mineur) : Les commentaires des niveaux 2 et 3 donnent la capacité du mot (0 à 7, 0 à 15) au lieu de la valeur maximale réellement atteinte. Cela brouille la justification de la croissance des largeurs, qui est le cœur de l'exercice.
- **[nouveau]** RTL, ligne 13 (mineur) : Plusieurs fautes de frappe dans les commentaires nuisent à la lisibilité lors d'une relecture.
- **[nouveau]** Testbench, ligne 52 (mineur) : En cas d'échec, le bilan passe par un simple affichage : la simulation se termine normalement et un outil de régression ne peut pas détecter l'échec automatiquement.

## Ce que je retiens

### Fonctionnement du module

Mon module popcount16 est purement combinatoire : il prend un mot x de 16 bits et sort n sur 5 bits, le nombre de bits à 1 de x (de 0 à 16). Il n'y a ni horloge ni cycle : dès que x change, n se met à jour après le délai de propagation de la logique. Par exemple 0x0000 donne 0, 0xF00F donne 8, 0x8001 donne 2 et 0xFFFF donne 16. n fait 5 bits parce que 16 ne tient pas sur 4 bits (max 15).

### Utilité dans un vrai projet

Un popcount sert à calculer un poids de Hamming : détection ou calcul de parité, distance entre deux mots (XOR puis popcount), mesure de la densité d'un masque de bits, ou compteur de requêtes actives dans un arbitre. Sur Basys 3, on peut par exemple compter combien des 16 switches sont à 1 et afficher le résultat sur l'afficheur 7 segments, en passant par un décodeur BCD/7 segments, ou sur les LED. On le retrouve aussi dans des blocs de codes correcteurs d'erreurs et de traitement de signal.

### Structure du code

Mon RTL est un arbre d'additionneurs à 4 niveaux, entièrement combinatoire, sans registre ni FSM. Le niveau 1 fait 8 sommes de 2 bits (x[2i] + x[2i+1]) sur 2 bits, valeurs 0 à 2. Le niveau 2 fait 4 sommes sur 3 bits, valeurs 0 à 4, le niveau 3 fait 2 sommes sur 4 bits, valeurs 0 à 8, et le niveau 4 fait l'addition finale dans un assign sur 5 bits, valeurs 0 à 16. Les boucles for dans le always_comb sont déroulées à la synthèse, donc ce n'est pas une chaîne linéaire : la profondeur est logarithmique (4 niveaux) au lieu de 15 additions en série. Le testbench teste les 65 536 valeurs avec $countones comme modèle, attend #1 après chaque x, compte les checks et les erreurs, puis termine par un $fatal ou un message PASS.

### Syntaxes SystemVerilog apprises

- `logic [1:0] n1 [8];` : tableau de 8 éléments de 2 bits, pratique pour stocker les sommes d'un niveau de l'arbre.
- `always_comb begin for (int i = 0; i < 8; i++) n1[i] = x[2*i] + x[2*i+1]; end` : bloc combinatoire avec boucle déroulée à la synthèse, qui décrit du matériel en parallèle et non une exécution séquentielle.
- `assign n = n3[0] + n3[1];` : affectation continue pour la dernière somme, sur 5 bits.
- `5'($countones(v))` : cast de taille vers 5 bits du résultat de $countones, fonction de simulation qui sert de modèle de référence (non synthétisable comme référence du DUT).
- `n !== expected_n` : comparaison stricte qui détecte aussi les X et Z, plus sûre que != dans un testbench.
- `$error("x=0x%h attendu=%0d obtenu=%0d", x, expected_n, n);` : message d'erreur formaté ; %0d supprime les espaces de tête, ce qui rend le log plus lisible et plus facile à filtrer.

### Pièges à éviter

- Les commentaires de largeur étaient faux : j'avais écrit « 0 à 7 » pour un quartet (max 4) et « 0 à 15 » pour la somme de deux quartets (max 8). Ce qu'il faut justifier, c'est que 4 ne tient pas sur 2 bits donc il faut 3 bits, et que 8 ne tient pas sur 3 bits donc il faut 4 bits, et non la capacité maximale du mot.
- Oublier le 5e bit : sur 4 bits, 16 vaudrait 0 par débordement et 0xFFFF donnerait un résultat faux. Il faut que la somme finale soit bien sur 5 bits.
- Écrire une boucle qui accumule bit par bit (n = n + x[i]) crée une chaîne linéaire d'additionneurs, plus lente en profondeur logique, alors que l'exercice vise l'arbre.
- Dans le testbench, oublier le délai (#1) entre l'affectation de x et la comparaison : on lirait l'ancienne valeur de n, sans laisser le temps à la logique combinatoire de se propager.
- Le formatage des logs : %d sans 0 ajoute des espaces de tête et « 0x %h » met un espace entre le préfixe et la valeur, ce qui rend les logs moins lisibles et moins filtrables. Il vaut mieux écrire 0x%h et %0d.
- Les fautes de frappe dans les commentaires (« posibles », « trosieme », « derneir », « le resultats max ») nuisent à la relecture d'un README ou d'un code que je garde comme référence.

### Ressources sur Basys 3

| Ressource | Estimation | D’où ça vient dans mon code |
|---|---|---|
| LUT | 15 à 30 | l.15-35 : l'arbre complet (8 additionneurs 1+1, 4 additionneurs 2+2, 2 additionneurs 3+3, 1 additionneur 4+4) est aplati par Vivado en une fonction de 16 entrées et 5 sorties. Avec des LUT6, on obtient typiquement des compresseurs 6:3 d'environ 3 LUT chacun, plus la sommation finale, soit autour d'une vingtaine de LUT. |
| CARRY4 | 0 à 2 | l.28 et l.35 : les additions 3+3 et 4+4 peuvent être mappées sur un CARRY4, mais à ces petites largeurs Vivado les réalise souvent entièrement en LUT. |
| FF | 0 | Aucun always_ff : le module est purement combinatoire, ce qui est normal pour cet exercice, mais il faudra registrer entrée et sortie dans le top. |
| E/S (IOB) | 21 | Ports x[15:0] (16 entrées) et n[4:0] (5 sorties), si le module est utilisé directement comme top. |

**Chemin critique à 100 MHz :** Il n'y a aucun registre dans ce module, donc pas de chemin registre à registre : le seul chemin est combinatoire, de x vers n, sur environ 4 à 6 niveaux de LUT (voire un peu de CARRY4), soit à peu près 3 à 5 ns avec le routage. Encadré par des registres dans un top, il tient largement dans les 10 ns de la période à 100 MHz sur un -1. En top direct, les chemins IO ne seraient pas contraints sans set_input_delay/set_output_delay.

- Vivado ne conserve pas forcément ta structure en arbre telle quelle : après aplatissement, l'optimisation logique réassocie les additions en compresseurs adaptés aux LUT6. Les signaux intermédiaires n1, n2 et n3 peuvent disparaître de la netlist.
- Les additions de petite largeur sont souvent réalisées sans CARRY4, entièrement en LUT, car Vivado juge la chaîne de retenue non rentable à 2-4 bits.

---

<details>
<summary>Commandes Git pour une version</summary>

```bash
git add c6_popcount16
git commit -m "c6 popcount16: v3"
git tag c6-v3
git push && git push --tags
```

</details>
