# 🎓 El Professor LODEX

**Je m'occupe de la technique, vous faites les choix.**

<p align="center">
  <img src="./docs/image/elProfessorASCII.png" alt="El Professor LODEX" width="650">
</p>

El Professor LODEX est un assistant interactif en ligne de commande permettant de configurer et d'administrer une instance [LODEX](https://www.lodex.fr/) directement depuis un terminal.

Il s'appuie sur l'API de LODEX pour automatiser certaines opérations répétitives et faciliter la création de sites de valorisation de données.

> **Version 0.1.0 — Proof of Concept (POC)**
>
> Ce projet est expérimental. Il est recommandé de l'utiliser sur des instances de test.

## Pourquoi El Professor LODEX ?

La configuration d'une instance LODEX nécessite plusieurs opérations : import des données, déclaration des champs, choix des formats, configuration des facettes, création des graphiques, publication…

El Professor LODEX propose d'accompagner l'utilisateur dans ces différentes étapes, tout en lui laissant la maîtrise de ses choix.

Il ne remplace pas l'interface d'administration de LODEX, mais constitue un outil complémentaire permettant d'accélérer certaines opérations.

## Fonctionnalités

- Connexion à une instance LODEX locale ou distante.
- Import de fichiers avec sélection interactive du loader.
- Suivi de la progression des imports en temps réel.
- Détection automatique des types de données.
- Déclaration et formatage automatique des champs.
- Conversion des nombres et des booléens en chaînes de caractères.
- Gestion de la visibilité des champs.
- Configuration des syndications.
- Configuration des facettes.
- Configuration des champs de recherche.
- Création de graphiques.
- Publication et dépublication.
- Consultation du statut de l'instance.
- Réinitialisation de l'instance avec confirmation explicite.

## Deux modes d'utilisation

### Le parcours guidé

Le professeur vous accompagne dans les différentes étapes de configuration de votre instance :

1. Import des données.
2. Choix du loader.
3. Déclaration, formatage et visibilité des champs.
4. Configuration des syndications.
5. Configuration des facettes.
6. Configuration des champs de recherche.
7. Création des graphiques.
8. Publication.

Chaque étape peut être ignorée. Il est également possible d'interrompre le parcours et de reprendre la configuration ultérieurement en mode libre.

### Le mode libre

Un menu interactif permet d'accéder directement aux différentes fonctionnalités du professeur, sans suivre un ordre prédéfini.

Les commandes peuvent également être exécutées individuellement depuis le terminal.

## Graphiques disponibles

Cette première version permet de créer six types de graphiques :

- Diagramme en barres
- Diagramme circulaire
- Graphe à bulles
- Diagramme radar
- Carte de chaleur
- Graphe de réseau

Les graphiques sont créés à partir des champs déclarés dans LODEX et utilisent les formats et routines natifs de l'application.

## Prérequis

El Professor LODEX est destiné aux environnements Linux et Windows avec WSL, utilisant Bash.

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

Pour vous connecter à une instance distante, renseignez son adresse, son nom ainsi que vos identifiants LODEX.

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
| `lodex-create-chart` | Créer un graphique |
| `lodex-publish` | Publier l'instance |
| `lodex-unpublish` | Dépublier l'instance |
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

- Bash pour l'orchestration des opérations ;
- curl pour les communications avec l'API de LODEX ;
- jq pour la manipulation des données JSON ;
- fzf pour les menus et sélections interactives ;
- Node.js et Socket.IO pour le suivi des imports en temps réel.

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

---

*El Professor LODEX — Je m'occupe de la technique, vous faites les choix.*
## Licence

El Professor LODEX est distribué sous licence libre CeCILL v2.1.

Cette licence autorise l'utilisation, la modification et la redistribution
du logiciel dans les conditions définies par celle-ci.

- [Texte intégral de la licence](LICENSE)
- [Site officiel de la licence CeCILL](https://cecill.info/)
