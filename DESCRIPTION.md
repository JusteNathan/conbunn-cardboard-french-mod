# Traduction française — Conbunn Cardboard

Traduction complète en français de Conbunn Cardboard (Steam, appid 2004590) : interface, menus, options, tutoriels, dialogues des PNJ, galerie, noms de lieux et crédits.

## Contenu

- **124 textes d'interface** : menus, options, tutoriels, HUD, écrans de fin de zone, messages, noms de lieux.
- **91 dialogues de PNJ** : noms affichés et 101 répliques.
- **27 fiches de la galerie**.
- **8 noms de zone** des collectibles.
- **Crédits de fin**.

Non traduits : titres des CD (noms de morceaux d'origine), noms propres des personnages (Connie, Ibee, Samual…) et images du jeu.

## Fichiers installés

Le mod remplace trois fichiers de `ConbunnCardboard_Data` :

| Fichier | Contenu traduit |
|---|---|
| `level0` | Menu principal, options, galerie, crédits |
| `level1` | Dialogues PNJ, textes en jeu, collectibles |
| `sharedassets1.assets` | Textes d'interface partagés (pause, options en jeu) |

L'installateur copie les originaux dans `ConbunnCardboard_Data/_Backup_FR_Orig` avant remplacement. La désinstallation les restaure à l'identique.

## Langue

La traduction occupe l'emplacement de langue n°2 du jeu, renommé **Français** dans les options (ancien emplacement « Japonais »). L'installateur règle la langue enregistrée sur Français si la sauvegarde du jeu existe. Sinon : **Options → Langue → Français**.

## Installation

- **Windows** : double-clic sur `Traduction-Francaise.bat`, choix `1`.
- **Linux / Steam Deck** : `bash Traduction-Francaise.sh`, choix `1`.

Détection automatique du dossier Steam. Chemin manuel possible : `--path ".../Conbunn Cardboard/ConbunnCardboard_Data"`.

## Désinstallation

Choix `2` dans le script : restaure les fichiers d'origine et remet la langue sur English.

## Compatibilité

- Jeu Unity 2021.1.29f1 (Steam, Windows via Proton ou natif).
- Aucun fichier exécutable modifié : uniquement des données de texte sérialisées.
- Windows et Linux utilisent les mêmes fichiers de mod.
