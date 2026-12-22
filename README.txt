CONBUNN CARDBOARD - TRADUCTION FRANCAISE
=========================================

Traduction complete du jeu en francais : interface, menus, options, tutoriels,
dialogues des PNJ, fiches de la galerie, noms de lieux et credits.

Le mod remplace trois fichiers du jeu et sauvegarde les originaux avant de les
toucher. La desinstallation restaure exactement les fichiers d'origine.


CE QUI EST TRADUIT
------------------
- 124 textes d'interface : menus, options, tutoriels, HUD, ecrans de fin de zone,
  messages d'interet, noms de lieux dans les listes et les sauvegardes.
- 91 dialogues de PNJ : noms affiches et 101 repliques.
- 27 fiches de la galerie.
- 8 noms de zone des collectibles.
- Les credits de fin.

Non traduits : les titres des CD (noms de morceaux d'origine), les noms propres
des personnages (Connie, Ibee, Samual...), les images et logos du jeu.


COMMENT ACTIVER LE FRANCAIS
---------------------------
La traduction occupe l'emplacement de langue n°2 du jeu, renomme "Francais"
dans les options (l'emplacement "Japonais" d'origine).

L'installateur regle la langue sur Francais si la sauvegarde du jeu existe deja.
Sinon, au premier lancement : Options > Langue > Francais (troisieme choix).

L'ordre des langues dans les options reste : Espanol, English, Francais.


INSTALLATION - WINDOWS
----------------------
1. Decompressez l'archive du mod dans un dossier, par exemple Documents\CC-FR.
2. Fermez Conbunn Cardboard s'il est ouvert.
3. Double-cliquez sur Traduction-Francaise.bat.
4. Tapez 1 puis Entree pour installer.
5. Lancez le jeu.

Le script detecte tout seul le dossier du jeu via Steam. Si le jeu est sur un
autre disque et n'est pas trouve :

  Traduction-Francaise.bat install --path "D:\SteamLibrary\steamapps\common\Conbunn Cardboard\ConbunnCardboard_Data"

Installation manuelle (si le script echoue) :
1. Dans Steam : clic droit sur Conbunn Cardboard > Gerer > Parcourir les fichiers locaux.
2. Ouvrez ConbunnCardboard_Data.
3. Copiez-y les trois fichiers du dossier mod : level0, level1, sharedassets1.assets.
4. Lancez le jeu, puis Options > Langue > Francais.


INSTALLATION - LINUX / STEAM DECK
---------------------------------
1. Decompressez l'archive du mod.
2. Ouvrez un terminal dans ce dossier.
3. Fermez le jeu, puis lancez :

  bash Traduction-Francaise.sh

4. Tapez 1 puis Entree pour installer.
5. Lancez le jeu.

Sans menu :

  bash Traduction-Francaise.sh install
  bash Traduction-Francaise.sh uninstall
  bash Traduction-Francaise.sh status

Chemin manuel si besoin :

  bash Traduction-Francaise.sh install --path "/chemin/.../Conbunn Cardboard/ConbunnCardboard_Data"


DESINSTALLER
------------
Relancez le script et choisissez 2 (Desinstaller). Les trois fichiers d'origine
sont restaures depuis ConbunnCardboard_Data/_Backup_FR_Orig, le dossier de
sauvegarde est supprime, et la langue du jeu est remise sur English.

Si la sauvegarde d'origine a ete perdue : Steam > Conbunn Cardboard > Proprietes >
Fichiers installes > Verifier l'integrite des fichiers du jeu.


VERIFIER L'INSTALLATION
-----------------------
Choisissez 3 (Etat). Le script affiche pour chaque fichier :
- "installe (identique au mod)" : tout va bien.
- "original (mod non installe)" : les fichiers d'origine sont en place.
- "modifie (jeu mis a jour ?)" : une mise a jour Steam a change le jeu ; le mod
  doit etre reconstruit.

Il affiche aussi la presence de la sauvegarde d'origine et la langue enregistree.


FICHIERS MODIFIES
-----------------
ConbunnCardboard_Data/level0
ConbunnCardboard_Data/level1
ConbunnCardboard_Data/sharedassets1.assets

Sauvegarde : ConbunnCardboard_Data/_Backup_FR_Orig/ (creee par l'installateur)

Sauvegarde du jeu (Easy Save 3), modifiee par l'installateur pour regler la langue :
- Linux (Proton) : steamapps/compatdata/2004590/pfx/drive_c/users/steamuser/AppData/LocalLow/Keiby/ConbunnCardboard/SaveFile.es3
- Windows : %USERPROFILE%\AppData\LocalLow\Keiby\ConbunnCardboard\SaveFile.es3
Copie de l'original : SaveFile.es3.avant-mod


PROBLEMES FREQUENTS
-------------------
Le jeu reste en anglais
- Fermez le jeu, relancez le script (option 1), puis Options > Langue > Francais.

Le jeu affiche du japonais
- La langue enregistree est sur l'emplacement 2 sans le mod installe. Choisissez
  Francais dans les options si le mod est installe, English sinon.

"Le jeu est lance"
- Fermez completement Conbunn Cardboard et relancez le script.

"Jeu introuvable automatiquement"
- Passez le dossier ConbunnCardboard_Data avec --path "chemin complet".

Apres une mise a jour Steam
- Choisissez 3 (Etat). Si un fichier est "modifie", desinstallez puis reinstallez ;
  si le jeu a vraiment change, le mod doit etre refait.
- La desinstallation par le script restaure les fichiers sauvegardes. Apres une
  mise a jour, preferez "Verifier l'integrite des fichiers du jeu" dans Steam.


BON A SAVOIR
------------
- Aucun fichier d'origine n'est perdu : il est copie dans _Backup_FR_Orig avant
  remplacement.
- Le mod est en francais uniquement dans le jeu ; il ne change rien d'autre.
- Le dossier mod peut etre copie tel quel de Windows vers Linux et inversement.
