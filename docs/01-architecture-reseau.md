# 🌐 Architecture Réseau & Plan d'Adressage du Lab

## 1. Topologie Réseau VirtualBox

Chaque machine virtuelle du Lab dispose de **2 cartes réseau (NIC)** configurées automatiquement par [`scripts/deploy-virtualbox-lab.ps1`](../scripts/deploy-virtualbox-lab.ps1) :

- **Carte 1 (`NIC 1` — Mode NAT) :** Permet à chaque machine virtuelle d'accéder à Internet (téléchargement des paquets Ubuntu `apache2`, `mariadb-server`, `php`, GLPI et mises à jour Windows) de manière isolée.
- **Carte 2 (`NIC 2` — Réseau Interne `Lab-AD-GLPI`) :** Réseau LAN privé isolé (`192.168.56.0/24`) dédié aux communications internes d'entreprise (Active Directory, DNS, DHCP, synchronisation LDAP et remontée d'inventaire GLPI).

---

## 2. Plan d'Adressage IP (`Lab-AD-GLPI` — `192.168.56.0/24`)

| Nom Machine | OS | Rôles | RAM / vCPU | IP LAN (`NIC 2`) | Masque | DNS Préféré |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`SRV-AD-01`** | Windows Server 2022 Standard | Contrôleur de domaine (`lab.local`), AD DS, DNS, DHCP | 4 Go / 2 vCPU | `192.168.56.10` *(Statique)* | `255.255.255.0` | `127.0.0.1` |
| **`SRV-GLPI-01`** | Ubuntu Server 24.04.3 LTS | Serveur ITSM GLPI 10 (Apache2, MariaDB, PHP 8.3) | 2 Go / 2 vCPU | `192.168.56.20` *(Statique)* | `255.255.255.0` | `192.168.56.10` |
| **`PC-CLIENT-01`** | Windows 10 Enterprise LTSC | Poste collaborateur joint au domaine + Agent GLPI | 4 Go / 2 vCPU | `192.168.56.101` *(DHCP AD)* | `255.255.255.0` | `192.168.56.10` |

---

## 3. Étendue DHCP configurée sur `SRV-AD-01`
- **Nom de l'étendue :** `Pool-Collaborateurs-Clermont`
- **Plage distribuée :** `192.168.56.100` à `192.168.56.200`
- **Masque de sous-réseau :** `255.255.255.0` (`/24`)
- **Option 006 (Serveurs DNS) :** `192.168.56.10`
- **Option 015 (Nom de domaine DNS) :** `lab.local`
