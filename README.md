# Odoo-Promodis-labs — ERP Odoo 20 Community

Environnement local Windows : Odoo 20, PostgreSQL 16 et Docker Compose v2.
L'image officielle `odoo:20.0` fournit la version Community.

## Installation

1. Installer [Docker Desktop pour Windows](https://docs.docker.com/desktop/setup/install/windows-install/) avec le backend WSL 2, puis démarrer Docker Desktop en mode conteneurs Linux.
2. Dans PowerShell, à la racine du projet :

```powershell
docker --version
docker compose version
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init.ps1
docker compose config --quiet
docker compose up -d --build
docker compose ps
docker compose logs -f odoo
```

3. Ouvrir http://localhost:8069. Créer une base nommée `tenant_demo` avec le mot de passe maître `admin_passwd` présent dans `config/odoo.conf`. Choisir séparément l'adresse et le mot de passe du premier administrateur Odoo.

Le script d'initialisation génère des secrets aléatoires sans écraser les fichiers existants. Les fichiers `.env`, `config/odoo.conf` et `secrets/db_password.txt` restent locaux. Ne pas changer le secret PostgreSQL après création du volume sans changer également le mot de passe du rôle dans PostgreSQL.

## Structure

```text
compose.yaml             Services, réseau et volumes persistants
Dockerfile               Extension de l'image officielle Odoo 20
.env.example             Version de l'image et port local
config/                  Modèle et configuration locale Odoo
addons/custom/           Modules métier développés dans ce projet
addons/third-party/      Modules externes compatibles Odoo 20
scripts/init.ps1         Initialisation locale sans écrasement
secrets/                 Mot de passe PostgreSQL local
backups/                 Exports de sauvegarde locaux
```

## Exploitation locale

```powershell
docker compose stop
docker compose start
docker compose restart odoo
docker compose down
```

`down` conserve les volumes PostgreSQL et le filestore Odoo. L'option `down -v` supprime définitivement ces données.

Pour créer le squelette d'un module après démarrage :

```powershell
docker compose exec odoo odoo scaffold erp_core /mnt/extra-addons/custom
```

Activer le mode développeur dans Odoo, actualiser la liste des applications, puis installer le module. Après ajout de dépendances au Dockerfile, reconstruire avec `docker compose up -d --build`.

## Organisation multitenant

Cette base utilise une base PostgreSQL par client : `tenant_demo`, `tenant_client1`, etc. Le filtre n'affiche que les noms `tenant_` suivis de lettres minuscules, chiffres ou underscores. Les clients partagent le processus Odoo et les modules ; ce socle ne fournit pas encore de routage par domaine ni d'isolation des ressources par client. Le multi-société dans une même base répond à un autre besoin.

L'accès HTTP est limité à la machine locale et PostgreSQL n'expose aucun port hôte. Le gestionnaire de bases est activé pour le développement. Avant une mise en production, prévoir le routage par domaine avec filtre adapté, HTTPS, la désactivation du gestionnaire de bases, les ressources et les sauvegardes automatiques testées. Une sauvegarde complète doit inclure la base et son filestore ; le gestionnaire de bases Odoo permet un export ZIP avec filestore à conserver dans `backups/`.

Les tags `20.0` et `16` reçoivent des mises à jour. Pour un déploiement reproductible, figer les images par digest après validation. Une montée de version majeure d'Odoo exige une migration des bases ; changer simplement le tag ne suffit pas.

Le [guide de recette et de mise en service DigiPlus](docs/recette-digiplus.md) décrit l’instance de test, la reprise des exports Excel ou CSV et les vérifications avant bascule.

Référence : [image Docker officielle Odoo](https://hub.docker.com/_/odoo).
