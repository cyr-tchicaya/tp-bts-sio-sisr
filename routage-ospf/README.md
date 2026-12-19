# TP – Routage dynamique OSPF (Cisco Packet Tracer)

## Objectif

Configurer le protocole de routage dynamique **OSPF** sur une topologie de **5 routeurs Cisco** et vérifier la connectivité de bout en bout.

## Environnement

- **Cisco Packet Tracer**
- 5 routeurs **2811** + un routeur « Internet », 3 PC
- Modules **WIC-1ENET** ajoutés sur certains routeurs pour avoir 4 interfaces

## Étapes réalisées

### 1. Questions sur OSPF

- OSPF est un protocole **à états de liens** : chaque routeur connaît toute la topologie et calcule lui-même le meilleur chemin (algorithme **SPF de Dijkstra**).
- La **métrique** est un coût basé sur la bande passante (10⁸ / débit). La référence par défaut (100 Mbps) doit être ajustée (`auto-cost reference-bandwidth`) pour différencier les liens Gigabit.
- Le **routeur désigné (DR)** limite le nombre d'adjacences sur un réseau multi-accès.
- Le **masque inversé** (wildcard) indique les bits à vérifier (0) et ceux ignorés (1).

### 2. Mise en place de la topologie

- Nommage des routeurs, ajout de modules (routeur éteint), câblage des liaisons inter-routeurs.
- Adressage des interfaces et des PC, sauvegarde de la configuration.

### 3. Test avant OSPF

Un ping entre deux PC éloignés échoue (*Destination host unreachable*) : chaque routeur ne connaît que ses réseaux directement connectés.

### 4. Configuration d'OSPF

- Activation d'OSPF (processus 10, aire 0) sur tous les routeurs.
- Vérification des **adjacences à l'état FULL** (`show ip ospf neighbor`).
- Vérification des routes apprises (`show ip route ospf`) : chaque routeur connaît tous les réseaux.
- Ajout d'interfaces **loopback** annoncées dans OSPF.
- Le ping de bout en bout entre les PC réussit.

## Commandes utiles

```
enable
configure terminal
hostname R1

interface FastEthernet0/0
 ip address <IP> <MASQUE>
 no shutdown

router ospf 10
 network <RÉSEAU> <WILDCARD> area 0

do copy running-config startup-config

show ip interface brief
show cdp neighbors
show ip ospf neighbor
show ip route ospf
```

## Problèmes rencontrés et solutions

| Problème | Cause | Solution |
| --- | --- | --- |
| Lien « protocol down » entre deux routeurs | Câble défectueux dans la simulation | Recréation du câble |
| Adresses IP sur les mauvaises interfaces | Les modules ajoutés ont décalé le nom des interfaces | `show cdp neighbors` pour identifier le vrai voisin, `no ip address` puis réattribution |
| Configuration perdue après redémarrage | Pas de sauvegarde | `copy running-config startup-config` systématique |

## Ce que j'ai retenu

- Le routage dynamique évite de configurer des routes à la main sur chaque routeur et s'adapte aux pannes.
- `show cdp neighbors` est très utile pour vérifier le câblage réel.
- Toujours sauvegarder la configuration d'un routeur après une modification.
