# TP – Supervision réseau avec Zabbix

## Objectif

Mettre en place une supervision complète avec **Zabbix 7.0** : installation du serveur et de l'interface web, gestion des utilisateurs, tableau de bord partagé, alertes par e-mail, rapport PDF planifié et traitement d'un incident.

## Environnement

- Serveur **Debian 12 (bookworm)** en machine virtuelle, placé dans une DMZ
- **Apache 2.4** + **PHP 8.2**
- **Zabbix 7.0** (serveur, interface web, service de rapports)

## Étapes réalisées

### 1. Préparation du serveur web

- Configuration réseau de la VM et activation du routage IP (`net.ipv4.ip_forward=1`).
- Installation et vérification d'Apache (`dpkg --list`, `apt-cache policy`, `apachectl -v`).
- Observation des processus : un processus principal lancé par `root` et des processus fils sous `www-data`.
- Installation de PHP 8.2 avec le module Apache et le module MySQL, test avec une page `phpinfo()`.

### 2. Installation de Zabbix 7.0

- Vérification de la compatibilité du système (`/etc/os-release`).
- Démarrage du service `zabbix-server` : pollers (collecte), trappers (réception), alerter (alertes).
- Accès à l'interface web : le serveur supervise un premier hôte et remonte ses valeurs en temps réel.

### 3. Gestion des utilisateurs et des droits

- Création d'un **groupe d'utilisateurs** d'administration et d'un **rôle** `SISR`.
- Création de deux comptes : `admin1` (groupe d'administration) et `admin2` (groupe Invités).

### 4. Tableau de bord

- Tableau de bord « Supervision » avec un widget graphique **CPU** et une page **Problèmes actuels**.
- Diaporama automatique entre les pages, temporisation réduite de 30 à 10 secondes.
- **Partage avec des droits différents** : `admin1` en lecture-écriture, `admin2` en lecture seule.

### 5. Alertes par e-mail

- Configuration d'un type de média **SMTP** (Gmail) avec une adresse dédiée au TP.
- Test d'envoi réussi, puis association du média à l'administrateur pour tous les niveaux de gravité.

### 6. Rapport PDF planifié

- Installation de `zabbix-web-service` et de Google Chrome (utilisé en arrière-plan pour générer les PDF).
- Configuration de `zabbix_server.conf` (`StartReportWriters=1`, `WebServiceURL`) et de l'adresse de l'interface web (*Frontend URL*).
- Rapport quotidien à 8 h : le tableau de bord de la veille est envoyé en PDF par e-mail.

### 7. Gestion d'un incident

Après l'installation de nouveaux paquets, Zabbix a levé une alerte *Warning* : « Number of installed packages has been changed ».

1. **Détection** : statut `PROBLEM`
2. **Acquittement** avec un message expliquant la cause
3. **Clôture** par l'administrateur : `PROBLEM` → `CLOSING` → `RESOLVED`

## Commandes utiles

```bash
# Routage IP
nano /etc/sysctl.conf        # décommenter net.ipv4.ip_forward=1
sysctl -p

# Apache
apt-get update
dpkg --list apache2
apt-cache policy apache2
apachectl -v
systemctl status apache2

# PHP 8.2
apt install php8.2 libapache2-mod-php8.2 php8.2-mysql

# Zabbix
cat /etc/os-release
systemctl status zabbix-server
nano /etc/zabbix/zabbix_server.conf   # StartReportWriters=1 et WebServiceURL
systemctl restart zabbix-server
systemctl status zabbix-web-service
```

## Ce que j'ai retenu

- La supervision permet de **repérer un problème avant que les utilisateurs ne le signalent**.
- Les droits se gèrent par **groupes et rôles** : chacun voit et modifie seulement ce dont il a besoin.
- Un incident se traite en plusieurs temps : détection, prise en compte (acquittement), résolution, clôture.
- Les identifiants SMTP ne doivent jamais être publiés : on utilise une adresse dédiée et un mot de passe d'application.
