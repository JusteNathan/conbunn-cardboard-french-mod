# Traduction française — Conbunn Cardboard

[FR] Traduction complète du jeu en français : interface, menus, options, tutoriels, 91 dialogues de PNJ, 27 fiches de galerie, noms de lieux et crédits. Installation en 2 minutes, désinstallation propre, fichiers d'origine sauvegardés.

**Téléchargement :** [LIEN DU MOD — à coller ici]

---

## Ce que contient le mod

Trois fichiers, à placer dans le dossier `ConbunnCardboard_Data` du jeu :

- `level0`
- `level1`
- `sharedassets1.assets`

L'installateur sauvegarde les trois fichiers d'origine dans `ConbunnCardboard_Data/_Backup_FR_Orig` avant de les remplacer. La désinstallation les restaure à l'identique.

La traduction occupe l'emplacement de langue n°2 du jeu, renommé **Français** dans les options (c'était l'emplacement « Japonais »). Les langues Español et English du jeu restent inchangées.

---

## Installation — Windows (recommandé)

1. Décompressez l'archive du mod dans un dossier, par exemple `Documents\CC-FR`.
2. Fermez Conbunn Cardboard s'il est ouvert.
3. Double-cliquez sur **`Traduction-Francaise.bat`**.
4. Le script détecte tout seul le dossier du jeu. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. S'il n'est pas déjà en français : **Options → Langue → Français** (troisième choix).

« Traduction francaise installee dans : ... » = c'est bon.

### Installation manuelle (si le script échoue)

1. Dans Steam : clic droit sur **Conbunn Cardboard** → **Gérer** → **Parcourir les fichiers locaux**.
2. Ouvrez `ConbunnCardboard_Data`.
3. Copiez-y les trois fichiers du dossier `mod` : `level0`, `level1`, `sharedassets1.assets`.
4. Lancez le jeu, puis **Options → Langue → Français**.

### Le jeu est sur un autre disque ?

Le script lit les bibliothèques Steam et trouve le jeu où qu'il soit. S'il ne le trouve pas, lancez :

```
Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Conbunn Cardboard\ConbunnCardboard_Data"
```

---

## Installation — Linux / Steam Deck

1. Décompressez l'archive du mod.
2. Ouvrez un terminal dans ce dossier.
3. Fermez le jeu, puis lancez :

```
bash Traduction-Francaise.sh
```

4. Tapez **`1`** puis **Entrée** pour installer.
5. Lancez le jeu. S'il n'est pas déjà en français : **Options → Langue → Français**.

### Sans menu

```
bash Traduction-Francaise.sh install
bash Traduction-Francaise.sh uninstall
bash Traduction-Francaise.sh status
```

Le script détecte Steam (`~/.steam`, `~/.local/share/Steam`, Flatpak, `/media`, `/mnt`). Sinon :

```
bash Traduction-Francaise.sh install --path "/chemin/.../Conbunn Cardboard/ConbunnCardboard_Data"
```

---

## Désinstaller

Relancez le script et choisissez **`2`** (Désinstaller). Il restaure les trois fichiers d'origine depuis `_Backup_FR_Orig`, supprime ce dossier et remet la langue du jeu sur **English**.

Si la sauvegarde d'origine a disparu : Steam → Conbunn Cardboard → Propriétés → Fichiers installés → **Vérifier l'intégrité des fichiers du jeu**.

---

## Vérifier l'installation

Choisissez **`3`** (État) dans le menu. Le script affiche pour chaque fichier :

- `installe (identique au mod)` — tout va bien.
- `original (mod non installe)` — les fichiers d'origine sont en place.
- `modifie (jeu mis a jour ?)` — une mise à jour Steam a changé le jeu. Le mod doit être reconstruit : signalez-le sur la page du mod.

---

## Ce qui est traduit

- 124 textes d'interface : menus, options, tutoriels, HUD, écrans de fin de zone, messages, noms de lieux.
- 91 dialogues de PNJ (noms et 101 répliques).
- 27 fiches de la galerie.
- 8 noms de zone des collectibles.
- Les crédits de fin.

Non traduits : les titres des CD (noms de morceaux d'origine), les noms propres des personnages (Connie, Ibee, Samual…) et les images ou logos du jeu.

---

## Problèmes fréquents

**Le jeu reste en anglais**
- Le jeu était-il fermé pendant l'installation ? Fermez-le et recommencez.
- Vérifiez que les trois fichiers sont dans `Conbunn Cardboard/ConbunnCardboard_Data`.
- Dans le jeu : **Options → Langue → Français**.

**Le jeu affiche du japonais**
- La langue enregistrée est sur l'emplacement 2 sans le mod. Choisissez **Français** si le mod est installé, **English** sinon.

**« Le jeu est lancé »**
- Fermez complètement le jeu et relancez le script.

**« Jeu introuvable automatiquement »**
- Passez le dossier `ConbunnCardboard_Data` à la main avec `--path "chemin complet"`.

**Après une mise à jour Steam**
- Choisissez **`3`** (État). Si un fichier est « modifié », désinstallez puis réinstallez ; si le jeu a vraiment changé, le mod doit être refait.

---

## Bon à savoir

- Les fichiers d'origine sont copiés dans `_Backup_FR_Orig` avant remplacement : rien n'est perdu.
- Le mod ne change rien d'autre que les textes du jeu.
- Le dossier `mod` peut être copié tel quel de Windows vers Linux et inversement (mêmes fichiers).

---

## Signaler un problème

Indiquez : Windows ou Linux, votre version du jeu (après mise à jour ?), l'écran où la traduction manque, et le texte exact affiché en anglais. Avec ça, la correction est rapide.
