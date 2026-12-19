# TP – Serveur DNS sous Linux (Bind9)

## Objectif

Mettre en place un serveur **DNS** avec **Bind9** pour un domaine interne : zone directe, zones inverses, puis tests de résolution.

## Environnement

- Conteneur **LXC Debian 12** sous **Proxmox** (5 Go de disque, 512 Mo de RAM), plus léger qu'une VM
- Réseau découpé en trois zones : **cœur** (serveurs), **DMZ** et **usagers**
- Serveur **DHCP** existant (`isc-dhcp-server`)
- Domaine interne d'exemple : `mlif.local` (contexte fictif du TP)

## Étapes réalisées

### 1. Création du conteneur

Création d'un conteneur LXC dans le réseau cœur, puis vérification de l'accès à Internet.

### 2. Adresse fixe par réservation DHCP

Un serveur DNS doit toujours garder la même adresse. L'adresse est réservée sur le serveur DHCP à partir de l'adresse MAC du conteneur, **en dehors de la plage distribuée**. Le conteneur relance son interface (`ifdown` / `ifup`) et reçoit l'adresse réservée.

### 3. Installation et configuration de Bind9

- Installation du paquet `bind9` (version 9.18).
- Déclaration dans `/etc/bind/named.conf.local` d'une **zone directe** et d'une **zone inverse par sous-réseau** (cœur, DMZ, usagers).
- **Zone directe** : nom → adresse IP (enregistrements `A`).
- **Zones inverses** : adresse IP → nom (enregistrements `PTR`).
- Vérification de chaque fichier avant le démarrage du service.

Exemple de déclaration (valeurs génériques) :

```conf
// /etc/bind/named.conf.local
zone "mlif.local" {
    type master;
    file "/etc/bind/mlif.directe";
};

zone "X.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/mlif-COEUR.inverse";
};
```

### 4. Tests de résolution

Trois méthodes : `nslookup`, `dig` et `ping`. Les trois confirment que c'est bien notre serveur qui répond.

- Les noms de notre zone sont résolus avec le drapeau **`aa`** (*authoritative answer*) : notre serveur fait autorité.
- Un nom extérieur (ex. `free.fr`) est résolu en **réponse non autoritaire** : le serveur a interrogé d'autres serveurs DNS.
- Une deuxième requête répond en 0 ms grâce au **cache**.

## Commandes utiles

```bash
apt install bind9
named-checkconf                                   # vérifier la configuration
named-checkzone mlif.local /etc/bind/mlif.directe # vérifier une zone
systemctl restart bind9 && systemctl status bind9

nslookup srv-dns.mlif.local <IP_DNS>
dig srv-dhcp.mlif.local
dig -x <IP>                                       # résolution inverse
```

## Ce que j'ai retenu

- Un serveur DNS ne gère que **ses propres zones** ; pour le reste, il interroge les serveurs racines ou un **redirecteur**.
- Configurer un **redirecteur** (forwarder) évite les problèmes si le réseau bloque les requêtes vers les serveurs racines.
- Toujours vérifier la syntaxe avec `named-checkconf` et `named-checkzone` avant de redémarrer le service.
- Les messages « network unreachable » au démarrage venaient de l'IPv6, absent du réseau : ils n'empêchaient pas le service de fonctionner.
