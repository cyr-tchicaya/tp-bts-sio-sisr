# TP – Blocage des intrusions par force brute avec Fail2Ban

## Objectif

Protéger un serveur Linux contre les attaques par **force brute** (SSH et Apache) avec **Fail2Ban**, puis tester la protection.

## Environnement

- 5 machines virtuelles **Debian** : un routeur Linux, un serveur DNS, un serveur web (DMZ), un poste d'administration et un poste client (réseau usagers)
- **OpenSSH**, **Apache**, **Fail2Ban**

## Étapes réalisées

### 1. Préparation du réseau

- Routeur Linux avec trois interfaces (cœur, DMZ, usagers) et **routage IP activé** (`net.ipv4.ip_forward=1`).
- Serveur DHCP pour le réseau usagers, tests de connectivité entre toutes les machines.

### 2. SSH et SFTP

- Installation d'OpenSSH sur le serveur web, connexion depuis le poste d'administration à travers le routeur.
- Test d'une connexion **SFTP** (transfert de fichiers sécurisé).

### 3. Configuration de Fail2Ban

- Une **jail** `sshd` surveille `/var/log/auth.log`.
- `jail.conf` est copié en **`jail.local`** : on ne modifie jamais `jail.conf`, qui peut être écrasé lors d'une mise à jour.
- Réglages personnalisés :
  - **liste blanche** pour l'adresse d'administration (ne pas se bannir soi-même) ;
  - 5 tentatives autorisées (`maxretry`) ;
  - durée de bannissement portée à 1 heure (`bantime`) ;
  - alerte par e-mail avec les logs (`action_mwl`) et sujet personnalisé pour identifier le serveur.

### 4. Filtres

- Étude du filtre `sshd.conf` : il reconnaît les échecs de connexion dans les logs grâce à des **expressions régulières** (`failregex`).
- Test du filtre sur les vrais logs avec `fail2ban-regex`.

### 5. Tests

- Bannissement et débannissement manuels d'une IP fictive (`banip` / `unbanip`).
- **Test de force brute SSH** depuis le poste d'administration : après plusieurs échecs, l'adresse source est bannie et les connexions suivantes sont refusées.
- Activation de jails supplémentaires pour Apache (`apache-auth` et un filtre personnalisé pour les erreurs 404) → 3 jails actives.
- Test d'une attaque par **déni de service simulée** dans le labo, avec l'outil `hping3`.

## Commandes utiles

```bash
cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
systemctl enable --now fail2ban

fail2ban-client status
fail2ban-client status sshd
fail2ban-client get sshd bantime
fail2ban-client set sshd banip <IP>
fail2ban-client set sshd unbanip <IP>

fail2ban-regex /var/log/auth.log /etc/fail2ban/filter.d/sshd.conf
ls /etc/fail2ban/filter.d/ | grep apache
```

Extrait de configuration (valeurs génériques) :

```ini
# /etc/fail2ban/jail.d/custom.conf
[DEFAULT]
ignoreip = 127.0.0.1/8 <IP_ADMIN>
bantime  = 3600
maxretry = 5
destemail = <adresse_alertes>
action = %(action_mwl)s

[apache-auth]
enabled = true
```

## Ce que j'ai retenu

- Fail2Ban lit les **logs**, repère les échecs répétés et **bannit l'adresse IP** source au niveau du pare-feu.
- Il est simple et gratuit, mais **limité** : il bloque une IP repérée, il ne suffit pas à sécuriser un système à lui seul.
- Pour SSH, la meilleure protection reste l'**authentification par clés** et l'interdiction de la connexion root par mot de passe.
- Beaucoup de temps passé à dépanner le réseau entre les VM (routes et IP perdues au redémarrage) : rendre les configurations **persistantes** est essentiel.
