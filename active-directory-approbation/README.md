# TP – Approbation de domaine Active Directory

## Objectif

Créer une **approbation de forêts unidirectionnelle entrante** entre deux domaines Active Directory :

- **SIEGE** (`siege.dom1`) – serveur `AD`
- **FILIALE** (`filiale.dom2`) – serveur `AD2`

Les utilisateurs de SIEGE doivent pouvoir accéder aux ressources de FILIALE, mais pas l'inverse.

## Environnement

- 2 serveurs **Windows Server** virtualisés sous **Proxmox**
- Rôles **AD DS** et **DNS** sur chaque serveur
- Adresses IP fixes sur un même réseau privé de test

## Étapes réalisées

### 1. Préparation

- Démarrage des deux contrôleurs de domaine.
- Configuration d'une IP fixe sur AD2 (DNS pointant sur lui-même).
- Instantané (snapshot) de la VM avant les modifications, pour pouvoir revenir en arrière.

### 2. Sécurisation des ressources avec la stratégie AGDLP

**AGDLP** : les **A**ccounts (comptes) vont dans des groupes **G**lobaux, qui vont dans des groupes **D**omaine **L**ocal, qui reçoivent les **P**ermissions.

Dans SIEGE :

| Élément | Type | Rôle |
| --- | --- | --- |
| `utilPriv` | Utilisateur | Compte de test |
| `G_UtilPriv` | Groupe global | Regroupe les utilisateurs |
| `G_RessPrivLocal` | Groupe domaine local | Reçoit les droits sur la ressource |
| `partagePriv` | Partage | Contrôle total pour `G_RessPrivLocal` (partage + NTFS) |

La même structure a été recréée dans FILIALE (`utilPrivFILIALE`, `G_UtilPrivFILIALE`, `G_RessPrivLocalFILIALE`, `partagePrivFILIALE`).

**Tests** : connexion au partage avec `net use`, puis création et modification d'un fichier → l'accès en écriture fonctionne dans les deux domaines.

> Problème rencontré : un « Accès refusé » à l'écriture. Cause : l'utilisateur n'était pas membre du groupe global. Une fois ajouté, l'accès a fonctionné.

### 3. Préparation DNS de l'approbation

Chaque domaine doit pouvoir résoudre le nom de l'autre : création d'un **redirecteur conditionnel** sur chaque serveur DNS (AD → `filiale.dom2`, AD2 → `siege.dom1`).

### 4. Création de l'approbation – diagnostic d'un échec

L'assistant « Nouvelle approbation » échouait avec l'erreur *« Cette opération ne peut pas être effectuée sur le domaine actuel »*.

**Diagnostic** : en comparant les SID des comptes Administrateur, les deux domaines avaient **le même SID de domaine**.

**Cause** : les deux VM avaient été créées à partir du même modèle Windows Server **sans être généralisées avec `sysprep`**. Elles avaient donc le même SID machine, transmis aux domaines. Windows refuse une approbation entre deux domaines au SID identique, car il ne pourrait plus distinguer leurs comptes.

**Solution** : recréer AD2 à partir d'une VM généralisée avec `sysprep`, puis recréer le domaine `filiale.dom2`.

## Commandes utiles

```powershell
# Connexion à un partage avec un autre compte
net use \\<serveur>\partagePriv /user:SIEGE\utilPriv

# Vérifier les groupes d'un utilisateur
net user utilPrivFILIALE /domain

# Vérifier les membres d'un groupe et les droits d'un partage
net group G_RessPrivLocalFILIALE /domain
net share partagePrivFILIALE

# Afficher le SID de l'utilisateur connecté
whoami /user

# Généraliser une VM Windows avant de la cloner
C:\Windows\System32\Sysprep\sysprep.exe /generalize /oobe /shutdown
```

## Ce que j'ai retenu

- La stratégie **AGDLP** sépare les utilisateurs des droits : pour donner un accès, on ajoute simplement un compte dans un groupe.
- Une approbation nécessite que les **DNS** des deux domaines se résolvent mutuellement.
- Avant de cloner une VM Windows, il faut toujours la **généraliser avec sysprep** pour éviter les SID en double.
- Un snapshot avant une modification importante permet de revenir en arrière rapidement.
