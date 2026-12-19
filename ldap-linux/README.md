# TP – Annuaire LDAP sous Linux *(en cours)*

## Objectif

Mettre en place un **annuaire LDAP** sous Linux pour centraliser les comptes utilisateurs, puis permettre à un poste client de s'authentifier avec ces comptes.

## Environnement

- Serveur LDAP **Linux** virtualisé sous **Proxmox**, dans le réseau interne (cœur de réseau)
- Serveur **DHCP** (`isc-dhcp-server`) et serveur **DNS** existants
- Routeur Linux avec **relais DHCP** (`isc-dhcp-relay`)
- Poste client **GNOME** dans le réseau des utilisateurs

## Étapes réalisées

### 1. Travail préalable

- Ajout d'un DNS public (`8.8.8.8`) comme DNS secondaire dans la configuration DHCP, après le DNS interne.
- Installation d'un **relais DHCP** sur le routeur : il transmet les demandes DHCP des autres réseaux vers le serveur DHCP.

### 2. Adresse fixe pour le serveur LDAP

- Connexion de la VM au bon réseau dans Proxmox.
- **Réservation d'adresse** dans le DHCP à partir de l'adresse MAC du serveur : il reçoit toujours la même IP.

```conf
# /etc/dhcp/dhcpd.conf – réservation (valeurs génériques)
host serveur-ldap {
    hardware ethernet <ADRESSE_MAC>;
    fixed-address <IP_SERVEUR_LDAP>;
}
```

```bash
systemctl restart isc-dhcp-server
systemctl status isc-dhcp-server
systemctl status isc-dhcp-relay
ip a   # vérifier l'adresse reçue
```

## Étapes à venir

- [ ] Enregistrement DNS du serveur LDAP
- [ ] Ajout d'utilisateurs dans l'annuaire
- [ ] Authentification d'un poste client GNOME avec un compte LDAP
- [ ] Restrictions sur les comptes (accès au panneau de configuration, message avant connexion)
- [ ] Modifications de l'annuaire au format **LDIF**

## Ce que j'ai retenu (pour l'instant)

- Un **relais DHCP** permet d'utiliser un seul serveur DHCP pour plusieurs réseaux séparés par un routeur.
- Une **réservation DHCP** est plus simple à gérer qu'une IP fixe configurée à la main sur chaque serveur.
