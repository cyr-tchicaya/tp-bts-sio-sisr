# TP – Déploiement d'un service Docker

## Objectif

Installer Docker sur un serveur Debian, apprendre à gérer des **images** et des **conteneurs**, créer sa propre image, rendre un service accessible depuis l'extérieur et conserver des données avec un **volume**.

## Environnement

- Serveur **Debian 12 (bookworm)** en machine virtuelle
- **Docker Engine** installé depuis le dépôt officiel Docker
- Images utilisées : `hello-world`, `ubuntu`, `debian`, `nginx:alpine`

## Étapes réalisées

### 1. Installation de Docker

- Suppression d'une éventuelle ancienne version.
- Ajout de la clé GPG et du dépôt officiel Docker (branche `stable`).
- Installation de `docker-ce`, `docker-ce-cli`, `containerd.io` et des plugins Buildx et Compose.
- Ajout de l'utilisateur au groupe `docker` pour utiliser Docker sans `sudo`.

> ⚠️ Être membre du groupe `docker` revient en pratique à avoir les droits root : on n'y ajoute que des utilisateurs de confiance.

### 2. Vérification

- `docker version` montre l'architecture **client / serveur** : la commande `docker` (client) envoie ses ordres au démon `dockerd` (serveur) via une API.
- `docker run --rm hello-world` confirme que l'installation fonctionne.

### 3. Gestion des images et des conteneurs

- Recherche sur le Docker Hub (`docker search`), en vérifiant toujours l'auteur de l'image (images officielles marquées `[OK]`).
- Téléchargement avec ou sans tag (`ubuntu`, `ubuntu:lunar`).
- Lancement, liste (`docker ps`, `docker ps -a`), arrêt et suppression de conteneurs.
- Conteneur interactif (`-it`), sortie sans l'arrêter avec `Ctrl+P` puis `Ctrl+Q`.

### 4. Création d'une image personnalisée

- Installation d'OpenSSH dans un conteneur Debian.
- Création d'une image à partir de ce conteneur avec `docker commit`.
- Sauvegarde dans une archive (`docker save`) puis restauration (`docker load`).

### 5. Rendre un service accessible

- Lancement du conteneur SSH en arrière-plan (`-d`) avec un **mappage de port** : le port `2222` de l'hôte est redirigé vers le port `22` du conteneur.
- Connexion SSH réussie depuis l'hôte sur le port 2222.

### 6. Volumes

- Création d'un volume `public-html`, monté dans un conteneur Nginx.
- Les fichiers du site sont stockés sur l'hôte et **conservés même si le conteneur est supprimé**.

## Commandes

Toutes les commandes du TP sont regroupées dans [`commandes.sh`](commandes.sh).

## Ce que j'ai retenu

- **Image** = modèle en lecture seule ; **conteneur** = image en cours d'exécution, avec une couche en écriture par-dessus.
- Docker isole les applications sans virtualiser tout un système : c'est plus léger qu'une machine virtuelle.
- Le **mappage de port** (`-p`) expose un service du conteneur sur le réseau de l'hôte.
- Les **volumes** séparent les données du conteneur : on peut recréer le conteneur sans perdre les données.
- En production, on éviterait d'autoriser la connexion SSH de root par mot de passe : on préfère un utilisateur dédié et l'**authentification par clés**.
