# 🎓 El Professor LODEX

**Je m'occupe de la technique, vous faites les choix.**

<p align="center">
  <img src="./docs/image/elProfessorASCII.png" alt="El Professor LODEX" width="650">
</p>

El Professor LODEX est un assistant expérimental en ligne de commande qui s'appuie sur l'API de [LODEX](https://www.lodex.fr/) pour simplifier la configuration et l'administration d'une instance.

Au-delà des opérations habituellement réalisées depuis l'interface d'administration, il propose des fonctionnalités inédites en combinant et en automatisant plusieurs opérations permises par l'API. Il permet ainsi d'effectuer en quelques instants des tâches qui nécessiteraient autrement de nombreuses manipulations manuelles.

Son objectif n'est pas de livrer un site LODEX clé en main, mais de vous épargner les tâches répétitives et les configurations fastidieuses afin de vous permettre de vous concentrer sur l'essentiel : la valorisation de vos données.

> **Proof of Concept (POC) — Version expérimentale**
>
> Ce projet est expérimental. Il est recommandé de l'utiliser sur des instances de test.

## Pourquoi El Professor LODEX ?

La configuration d'une instance LODEX nécessite plusieurs opérations : import des données, déclaration des champs, choix des formats, configuration des facettes, création des graphiques, publication…

El Professor LODEX propose d'accompagner l'utilisateur dans ces différentes étapes, tout en lui laissant la maîtrise de ses choix.

Il ne remplace pas l'interface d'administration de LODEX, mais constitue un outil complémentaire, aussi bien pour préparer une nouvelle instance que pour intervenir sur une instance déjà configurée.

### Des fonctionnalités inédites et des gains de temps

Le professeur ne se limite pas à reproduire les opérations de l'interface d'administration dans un terminal. Il combine plusieurs appels à l'API pour proposer notamment :

- Une analyse automatique des types de données à partir d'un échantillon du corpus.
- La déclaration en masse des champs, avec génération de libellés, renseignement des noms internes, transformers et formats adaptés.
- Des sélections de champs adaptées aux types de données pour certaines opérations de configuration.
- La modification simultanée de la visibilité de plusieurs champs.
- La création en série de graphiques partageant une configuration commune, avec des titres générés automatiquement.

Ces fonctionnalités associent des possibilités inédites dans l'interface et l'automatisation d'opérations déjà disponibles dans LODEX.

## Fonctionnalités

- Connexion à une instance LODEX locale ou distante.
- Import de fichiers avec sélection interactive du loader.
- Suivi de la progression des imports en temps réel.
- Détection automatique des types de données.
- Déclaration et formatage automatique des champs.
- Génération automatique de libellés lisibles.
- Renseignement des noms internes avec indication du type de données.
- Identification visuelle des types et usages des champs.
- Conversion des nombres et des booléens en chaînes de caractères.
- Gestion de la visibilité des champs.
- Configuration des syndications.
- Configuration des facettes.
- Configuration des champs de recherche.
- Création individuelle ou simultanée de plusieurs graphiques.
- Publication et dépublication.
- Consultation du statut de l'instance.
- Réinitialisation de l'instance avec confirmation explicite.

## Deux modes d'utilisation

### Le parcours guidé

Le professeur vous accompagne dans les principales étapes de configuration initiale de votre instance, afin de constituer une base de travail que vous pourrez ensuite enrichir et personnaliser :

1. Import des données.
2. Choix du loader.
3. Déclaration, formatage et visibilité des champs.
4. Configuration des syndications.
5. Configuration des facettes.
6. Configuration des champs de recherche.
7. Création des graphiques.
8. Publication.

Les opérations proposées peuvent être ignorées. Il est également possible d'interrompre le parcours et de poursuivre la configuration ultérieurement en mode libre.

### Le mode libre

Un menu interactif permet d'accéder directement aux différentes fonctionnalités du professeur, sans suivre un ordre prédéfini.

Ce mode est également destiné aux utilisateurs expérimentés qui souhaitent gagner du temps sur des opérations ponctuelles, compléter une configuration existante ou créer de nouveaux graphiques sans reprendre tout le parcours guidé.

Les commandes peuvent également être exécutées individuellement depuis le terminal.

## 🧠 Une configuration intelligente des champs

El Professor LODEX ne se contente pas de déclarer les colonnes d'un jeu de données. Il analyse leur contenu et propose une configuration adaptée, indépendamment de la structure initiale des données.

Les illustrations suivantes s'appuient sur un corpus de 100 notices bibliographiques.

### Détection automatique des types de données

Par défaut, le professeur analyse les 100 premiers documents importés afin d'identifier les types de données réellement présents dans chaque colonne.

| Type détecté | Description |
|---|---|
| `string` | Chaîne de caractères |
| `number` | Valeur numérique |
| `boolean` | Booléen |
| `array` | Tableau homogène de valeurs simples |
| `object` | Objet JSON |
| `array<object>` | Tableau d'objets |
| `array<array>` | Tableau de tableaux |
| `array<mixed>` | Tableau contenant différents types de valeurs |
| `mixed` | Colonne contenant plusieurs types de données |
| `unknown` | Type indéterminé |

Les valeurs nulles et les tableaux vides sont ignorés lors de cette analyse.

La taille de l'échantillon peut également être personnalisée.

<p align="center">
  <img src="./docs/image/typeDetection.png" alt="Détection automatique des types de données">
</p>

### Génération de libellés à partir des noms de colonnes

Les noms des colonnes provenant d'une API ou d'un fichier de données ne sont pas toujours adaptés à un affichage destiné aux utilisateurs.

Le professeur peut automatiquement générer des libellés plus lisibles en tenant compte des différentes conventions de nommage : camelCase, PascalCase, snake_case ou kebab-case.

| Colonne d'origine | Libellé généré |
|---|---|
| `publicationYear` | Publication Year |
| `publication_date` | Publication Date |
| `isOpenAccess` | Is Open Access |
| `author-name` | Author Name |
| `DOI` | DOI |
| `nombreCitations` | Nombre Citations |
| `paysAffiliation` | Pays Affiliation |
| `apc_list` | Apc List |
| `display_name` | Display Name |

Cette transformation concerne uniquement le libellé du champ LODEX. Les noms des colonnes et les données d'origine ne sont pas modifiés.

### Des noms internes explicites

Lors de la déclaration d'un champ, le professeur renseigne automatiquement son nom interne en associant le nom de la colonne d'origine au type de données final.

| Colonne d'origine | Libellé | Nom interne |
|---|---|---|
| `abstract` | Abstract | `abstract (string)` |
| `apc_list` | Apc List | `apc_list (object)` |
| `apc_paid` | Apc Paid | `apc_paid (object)` |
| `awards` | Awards | `awards (array<object>)` |
| `biblio` | Biblio | `biblio (object)` |

Cette convention facilite l'administration de l'instance, notamment lorsque le nombre de champs devient important.

Elle permet de retrouver rapidement la colonne d'origine et de connaître la nature des données manipulées, sans avoir à consulter la configuration de chaque champ.

**Résultat dans l'interface d'administration de LODEX :**

<p align="center">
  <img src="./docs/image/internalNames.png" alt="Noms internes des champs dans LODEX">
</p>

### Conversion des types de données

Lors de la création automatique des champs, le professeur propose de convertir les valeurs numériques et les booléens en chaînes de caractères.

Ces deux conversions peuvent être choisies indépendamment.

| Valeur d'origine | Type d'origine | Valeur transformée |
|---|---|---|
| `2026` | `number` | `"2026"` |
| `42` | `number` | `"42"` |
| `true` | `boolean` | `"true"` |
| `false` | `boolean` | `"false"` |

Le professeur ajoute directement le transformer correspondant dans la configuration du champ LODEX.

Le type indiqué dans le nom interne tient compte de cette conversion.

Par exemple, une colonne numérique `publicationYear` convertie en chaîne de caractères aura pour nom interne `publicationYear (string)`.

Les données importées restent inchangées.

### Configuration automatique des formats d'affichage

Le professeur adapte les formats d'affichage aux types de données détectés.

Pour les chaînes de caractères, plusieurs formats sont proposés :

- Paragraphe
- Phrase
- Titre
- Markdown
- Markdown dans une fenêtre modale
- Code
- Aucun format

Le format sélectionné est appliqué à l'ensemble des champs textuels concernés, y compris les champs numériques et booléens convertis en chaînes de caractères.

<p align="center">
  <img src="./docs/image/formatSelection.png" alt="Sélection du format des chaînes de caractères">
</p>

Les tableaux simples sont automatiquement configurés sous forme de listes non ordonnées, avec le caractère `◉` comme puce.

Par exemple, le tableau suivant :

```json
["France", "Allemagne", "Espagne"]
```

sera affiché sous la forme :

◉ France

◉ Allemagne

◉ Espagne

Les structures complexes ne font pas l'objet d'une mise en forme automatique spécifique.

### Création simultanée des champs

Une fois les différents choix effectués, le professeur présente un récapitulatif de la configuration retenue avant de procéder à la déclaration des champs.

Une seule opération permet ainsi de réaliser :

- La déclaration des champs
- La génération des libellés
- Le renseignement des noms internes
- L'ajout des transformers nécessaires
- L'application des formats d'affichage adaptés

<p align="center">
  <img src="./docs/image/fieldCreation.png" alt="Création automatique des champs LODEX">
</p>

### Préservation des champs existants

Le professeur identifie les colonnes pour lesquelles un champ a déjà été déclaré.

Il évite ainsi de créer inutilement des champs supplémentaires et permet de compléter progressivement une configuration existante.

Les colonnes techniques propres au fonctionnement de LODEX sont également exclues de la déclaration automatique.

### Gestion de la visibilité des champs

Par défaut, les champs nouvellement déclarés sont visibles sur les pages des ressources.

Cependant, certaines données peuvent être utiles pour la construction de graphiques, la configuration des facettes ou d'autres traitements, sans pour autant nécessiter un affichage sur les pages des ressources.

Le professeur permet de sélectionner simultanément plusieurs champs afin de :

- Masquer des champs actuellement visibles
- Rendre visibles des champs précédemment masqués

**Configuration depuis le terminal :**

<p align="center">
  <img src="./docs/image/fieldVisibility.png" alt="Sélection et masquage de plusieurs champs">
</p>

**Résultat dans l'interface d'administration de LODEX :**

<p align="center">
  <img src="./docs/image/hiddenFields.png" alt="Champs visibles et invisibles dans LODEX">
</p>

Masquer un champ ne signifie pas le supprimer. Sa configuration est conservée et il reste disponible pour les autres usages dans LODEX.

Cette fonctionnalité permet notamment de construire des pages de ressources plus lisibles, en évitant d'afficher des métadonnées techniques ou redondantes.

## 🎯 Des propositions adaptées aux données

Le professeur s'appuie sur les types de données détectés pour adapter les choix proposés lors de la configuration de l'instance.

### Identification visuelle des champs

Des pictogrammes facilitent l'identification des différents usages des champs dans les menus du terminal :

- Champs utilisés sur les pages des ressources
- Facettes
- Graphiques
- Champs de la page d'accueil
- Champs associés aux sous-ressources

Les indications relatives aux types de données complètent ces informations.

L'utilisateur peut ainsi identifier rapidement la nature et les usages des champs sans avoir à consulter individuellement leur configuration.

### Syndications

Les champs textuels peuvent être proposés pour les différentes syndications :

- Titre
- Sous-titre
- Description
- Détail 1
- Détail 2

Le professeur permet de modifier une seule syndication ou de redéfinir l'ensemble des syndications.

### Facettes et recherche

Lors de la configuration globale des facettes et des champs de recherche, le professeur propose les champs dont les types de données sont compatibles : chaînes de caractères, nombres et tableaux simples.

Les structures complexes sont écartées de cette sélection.

Deux modes de configuration sont disponibles :

- Modifier ponctuellement certains champs
- Redéfinir l'ensemble de la configuration

Un récapitulatif permet de visualiser les champs activés et désactivés.

<p align="center">
  <img src="./docs/image/facetsSummary.png" alt="Récapitulatif de la configuration des facettes">
</p>

## 📊 Création de graphiques

Cette première version permet de créer six types de graphiques :

| Type de graphique | Nombre de champs sources |
|---|---|
| Diagramme en barres | 1 |
| Diagramme circulaire | 1 |
| Graphe à bulles | 1 |
| Diagramme radar | 1 |
| Carte de chaleur (heatmap) | 2 |
| Graphe de réseau | 2 |

Les graphiques utilisent les formats et routines natifs de LODEX.

Les champs proposés lors de leur création sont sélectionnés en fonction de leur type.

### Configuration des graphiques

Selon le graphique choisi, le professeur permet de configurer :

- Le ou les champs sources
- Le titre ou le modèle d'intitulé du graphique
- Le nombre maximal de valeurs
- Le critère de tri
- Le sens du tri
- L'orientation, pour les diagrammes en barres

### Création simultanée de plusieurs graphiques

Pour les visualisations reposant sur un seul champ, le professeur permet de sélectionner plusieurs champs simultanément et de leur appliquer une configuration commune.

Il est ainsi possible de créer plusieurs graphiques en une seule opération.

Le modèle d'intitulé `Répartition par {label}` permet notamment de générer automatiquement un titre personnalisé pour chaque graphique, à partir du libellé du champ correspondant.

Par exemple :

| Champ sélectionné | Titre du graphique généré |
|---|---|
| Publication Year | Répartition par publication year |
| Language | Répartition par language |
| Countries | Répartition par countries |
| Keywords | Répartition par keywords |
| Identifiant DOI | Répartition par identifiant DOI |

Les libellés insérés dans les titres sont convertis en minuscules, à l'exception des mots entièrement en majuscules, comme DOI ou ISSN. Les libellés des champs restent inchangés. Cette règle ne distingue pas les noms propres des autres mots et ne traduit pas les libellés.

<p align="center">
  <img src="./docs/image/chartCreation.png" alt="Création simultanée de plusieurs graphiques">
</p>

L'utilisateur n'a donc pas besoin de connaître les routines de calcul de LODEX ni la structure technique de configuration des graphiques.

## ✨ Du terminal à une première configuration LODEX

Les opérations réalisées par le professeur sont directement répercutées dans LODEX.

Lorsque les opérations choisies sont terminées et que la publication a abouti, l'utilisateur peut consulter son instance depuis son navigateur.

À partir d'un simple fichier de données importé dans une instance existante, le professeur permet de préparer une base de travail pouvant comprendre, selon les choix effectués :

- Des pages de ressources
- Des libellés de champs plus lisibles
- Des formats d'affichage adaptés
- Des syndications
- Une recherche
- Des facettes
- Des graphiques

<p align="center">
  <img src="./docs/image/finalResult.png" alt="Exemple d'instance LODEX configurée avec le professeur">
</p>

Cette illustration présente un exemple de résultat, et non un site livré clé en main. Le professeur prend en charge une partie de la configuration technique ; le choix des visualisations pertinentes, la mise en contexte des données, les enrichissements et la personnalisation éditoriale et graphique restent du ressort de l'utilisateur.

L'utilisateur peut poursuivre ce travail depuis l'interface d'administration habituelle de LODEX et faire de nouveau appel au professeur en mode libre.

## 🛡️ Vous gardez la maîtrise de votre instance

Le professeur accompagne l'utilisateur sans lui imposer un parcours rigide.

- Les principales opérations font l'objet d'une confirmation explicite (`o` ou `n`), sans réponse par défaut. Une saisie vide ou invalide entraîne une nouvelle demande.
- Les opérations proposées dans le mode guidé peuvent être ignorées.
- Le parcours guidé peut être interrompu avec `q` lors des demandes de confirmation, en conservant les modifications déjà effectuées.
- Le mode libre permet de reprendre la configuration ultérieurement.
- Les champs peuvent être masqués ou rendus visibles sans être supprimés.
- Les modifications ponctuelles permettent de conserver le reste de la configuration.

Les opérations sont réalisées directement sur l'instance LODEX. L'interruption du professeur ne constitue donc pas une annulation des modifications précédemment effectuées.

## Prérequis

El Professor LODEX est destiné aux environnements Linux et Windows avec WSL, utilisant Bash.

Une instance LODEX existante et accessible, locale ou distante, ainsi que des identifiants disposant des droits d'administration sont nécessaires. Le professeur n'installe pas LODEX et ne crée pas l'instance elle-même.

Les principaux outils nécessaires sont :

| Outil | Version minimale retenue |
|---|---|
| Bash | |
| curl | 7.76 |
| jq | 1.6 |
| fzf | |
| Node.js | 22 |
| npm | |
| GNU coreutils et findutils | |

Sous Ubuntu ou Debian, les principales dépendances système peuvent être installées avec :

```bash
sudo apt update
sudo apt install git curl jq fzf bsdextrautils coreutils findutils ncurses-bin
```

Node.js et npm doivent également être disponibles. L'utilisation de [nvm](https://github.com/nvm-sh/nvm) est possible.

## Installation

```bash
git clone https://github.com/AnaelKremer/el-professor-lodex.git
cd el-professor-lodex
bash install.sh
```

Rechargez ensuite votre configuration Bash :

```bash
source ~/.bashrc
```

L'installation du professeur ne nécessite pas de droits administrateur.

Le programme est installé dans :

```text
~/.local/share/el-professor-lodex/
```

Un dossier destiné aux jeux de données est également créé :

```text
~/lodex-data/
```

## Première utilisation

Pour lancer le professeur :

```bash
el-professor-lodex
```

Choisissez ensuite le parcours guidé ou le mode libre.

Choisissez ensuite votre environnement :

- **Distant (serveur LODEX en ligne)** : renseignez l'adresse HTTPS du serveur ou de l'instance.
- **Local (LODEX installé sur votre ordinateur)** : l'adresse `http://localhost:3000` est proposée par défaut.

Si l'adresse contient le nom de l'instance, celui-ci est automatiquement proposé. Renseignez ou confirmez le nom de l'instance, puis saisissez vos identifiants LODEX.

Les connexions distantes nécessitent une adresse HTTPS.

## Commandes disponibles

| Commande | Description |
|---|---|
| `el-professor-lodex` | Lancer le professeur |
| `lodex-menu` | Ouvrir le menu interactif |
| `lodex-help` | Afficher l'aide |
| `lodex-login` | Se connecter à une instance |
| `lodex-logout` | Fermer la session locale |
| `lodex-import` | Importer un fichier |
| `lodex-create-fields` | Déclarer les champs |
| `lodex-detect-types` | Détecter les types de données |
| `lodex-list-fields` | Lister les champs déclarés |
| `lodex-set-visibility` | Configurer la visibilité des champs |
| `lodex-set-syndication` | Configurer les syndications |
| `lodex-set-facets` | Configurer les facettes |
| `lodex-set-searchable` | Configurer les champs de recherche |
| `lodex-create-chart` | Créer un ou plusieurs graphiques |
| `lodex-publish` | Lancer la publication des données |
| `lodex-unpublish` | Dépublier les données |
| `lodex-status` | Consulter le statut de l'instance |
| `lodex-reset` | Réinitialiser l'instance |

### Exemples

Déclarer automatiquement les champs avec une configuration interactive :

```bash
lodex-create-fields --auto --capitalize --interactive
```

Détecter les types de données à partir d'un échantillon de 500 documents :

```bash
lodex-detect-types 500
```

Masquer certains champs :

```bash
lodex-set-visibility hide
```

Afficher des champs précédemment masqués :

```bash
lodex-set-visibility show
```

## Personnalisation

### Dossier des jeux de données

Par défaut, le professeur propose de rechercher les fichiers à importer dans le dossier `~/lodex-data/`.

Il est possible de modifier ce comportement :

```bash
export LODEX_DATA_DIR="$HOME/mes-donnees"
```

### Durée maximale de surveillance des imports

Par défaut, la surveillance d'un import est limitée à deux heures.

Cette durée peut être personnalisée, en secondes :

```bash
export LODEX_IMPORT_TIMEOUT=14400
```

L'arrêt de la surveillance ne signifie pas nécessairement que l'import a été interrompu côté serveur.

## Authentification et sécurité

Le mot de passe est saisi de manière masquée et n'est pas enregistré dans un fichier de configuration.

Le professeur utilise un token d'authentification et un cookie temporaire pour communiquer avec l'API de LODEX.

Il est recommandé de fermer explicitement sa session après utilisation :

```bash
lodex-logout
```

Cette commande supprime les informations d'authentification locales. Elle ne révoque pas le token côté serveur.

En cas de fermeture brutale du terminal, un fichier de cookie temporaire peut subsister.

### Attention aux opérations destructives

La commande `lodex-reset` efface les données et la configuration de l'instance LODEX.

Une confirmation explicite, nécessitant de saisir le nom de l'instance, est demandée avant cette opération.

Il est recommandé d'exporter son modèle avant toute réinitialisation.

## Mise à jour

Depuis le dépôt Git cloné :

```bash
git pull
bash install.sh
source ~/.bashrc
```

Les jeux de données locaux sont conservés.

## Désinstallation

Depuis le dépôt Git cloné :

```bash
bash uninstall.sh
```

Le programme, ses dépendances Node.js et sa configuration Bash sont supprimés.

Les jeux de données et les instances LODEX ne sont pas supprimés.

## Fonctionnement technique

El Professor LODEX repose principalement sur :

- Bash pour l'orchestration des opérations
- curl pour les communications avec l'API de LODEX
- jq pour la manipulation des données JSON
- fzf pour les menus et sélections interactives
- Node.js et Socket.IO pour le suivi des imports en temps réel

Aucune modification du code source de LODEX n'est nécessaire.

## Limites connues

Cette première version constitue une preuve de concept.

- La détection des types repose par défaut sur un échantillon de 100 documents.
- Les imports sont transmis en un seul bloc. Les performances sur des fichiers volumineux restent à évaluer.
- Le suivi des imports suppose qu'aucun autre import concurrent n'est lancé sur la même instance.
- Certaines opérations de configuration impliquent plusieurs appels successifs à l'API. Il n'existe pas de mécanisme de retour arrière automatique en cas d'erreur ou d'interruption.
- La publication est asynchrone : le professeur confirme son lancement, mais ne surveille pas encore son achèvement.
- La compatibilité avec les anciennes versions de LODEX n'est pas garantie.
- Les environnements autres que Linux et WSL n'ont pas été validés.

## Contributions

Les suggestions, retours d'expérience et signalements de problèmes sont les bienvenus.

Ils pourront être déposés dans la rubrique Issues du dépôt GitHub.

## Ressources utiles

- [Site officiel de LODEX](https://www.lodex.fr/)
- [Documentation de LODEX](https://www.lodex.fr/docs/)
- [Code source de LODEX](https://github.com/Inist-CNRS/lodex)

## Licence

El Professor LODEX est distribué sous licence libre CeCILL v2.1.

Cette licence autorise l'utilisation, la modification et la redistribution
du logiciel dans les conditions définies par celle-ci.

- [Texte intégral de la licence](LICENSE)
- [Site officiel de la licence CeCILL](https://cecill.info/)

---

*El Professor LODEX — Je m'occupe de la technique, vous faites les choix.*
