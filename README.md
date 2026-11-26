# 🖥️ Lab Active Directory & Ticketing GLPI

## 🎯 Objectif du projet
Mise en place d'une infrastructure d'entreprise complète sous **VirtualBox** simulant l'environnement quotidien d'un **Technicien Support IT N1/N2** :
- Gestion centralisée des identités et des postes via **Active Directory (Windows Server 2022)**.
- Gestion de parc (CMDB), inventaire automatisé et traitement des tickets d'incidents/demandes via **GLPI (Ubuntu Server 24.04 LTS)**.
- Poste client **Windows 10/11 Pro** joint au domaine avec remontée automatique d'inventaire.

---

## 🏗️ Architecture du Lab

```mermaid
flowchart LR
    subgraph Réseau_Interne_Lab ["Réseau Interne Lab (192.168.56.0/24)"]
        DC["Windows Server 2022\nAD DS / DNS / DHCP\n192.168.56.10"]
        GLPI["Ubuntu Server 24.04\nServeur GLPI 10 (LAMP)\n192.168.56.20"]
        PC["Client Windows 10/11\nAgent GLPI installé\n192.168.56.101"]
    end
    PC -->|Authentification Kerberos / GPO| DC
    PC -->|Remontée Inventaire HTTP| GLPI
    GLPI -->|Synchronisation LDAP| DC
```

---

## 📂 Structure du dépôt

- [`docs/01-architecture-reseau.md`](docs/01-architecture-reseau.md) : Plan d'adressage IP, configuration des cartes VirtualBox (NAT + Réseau interne).
- [`docs/02-installation-ad-ds.md`](docs/02-installation-ad-ds.md) : Promotion du contrôleur de domaine, structure des Unités d'Organisation (OU), groupes de sécurité et GPO.
- [`docs/03-deploiement-glpi.md`](docs/03-deploiement-glpi.md) : Installation de la pile LAMP, configuration de GLPI 10 et liaison LDAP avec Active Directory.
- [`docs/04-cycle-ticket-itil.md`](docs/04-cycle-ticket-itil.md) : Cas pratique de traitement d'un ticket Incident et d'une Demande selon les bonnes pratiques ITIL.
- [`scripts/create-ad-users.ps1`](scripts/create-ad-users.ps1) : Script PowerShell de création automatisée des OU et d'import d'utilisateurs depuis un fichier CSV.
- [`scripts/install-glpi-agent.ps1`](scripts/install-glpi-agent.ps1) : Script de déploiement silencieux de l'agent GLPI sur les postes clients du domaine.

---

## 🛠️ Compétences mobilisées
- **Windows Server :** Active Directory Users & Computers (ADUC), GPO, DNS, DHCP, partage réseau.
- **Linux / ITSM :** Administration Ubuntu Server, Apache2, MariaDB, PHP, GLPI 10.
- **Automatisation :** PowerShell (module `ActiveDirectory`).
- **Méthodologie Support :** Qualification d'incidents, priorisation (Impact / Urgence), respect des SLA, documentation.
