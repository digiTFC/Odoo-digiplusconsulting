# Recette et mise en service DigiPlus

## Démarrer la recette locale

Depuis PowerShell à la racine du projet, utiliser le moteur Docker installé dans Ubuntu sous WSL. Le fichier `compose.recette.yaml` nécessite Docker Compose 2.24.4 ou plus récent.

```powershell
$recette = @('-d', 'Ubuntu', '--exec', 'docker', 'compose', '-p', 'multitenant-erp-recette', '-f', 'compose.yaml', '-f', 'compose.recette.yaml')
wsl.exe @recette up -d --build --wait
```

Ouvrir [Odoo Recette](http://localhost:8070). Le projet utilise ses propres volumes pour PostgreSQL et les pièces jointes. Le proxy écoute sur l’interface locale. Odoo et PostgreSQL utilisent un réseau interne et les tâches planifiées d’Odoo sont désactivées dans cette instance. Utiliser un nom de base de la forme `tenant_…`.

## Reprendre et rapprocher les données

1. Déposer les exports Excel (`.xlsx`) ou CSV dans `imports/`. Conserver les originaux et travailler sur des copies. Le dossier est ignoré par Git.
2. Pour chaque fichier, relever la date d’extraction, le périmètre, la feuille ou le séparateur, le nombre de lignes, la clé de référence et les totaux de contrôle disponibles.
3. Valider le tenant, les sociétés, la localisation comptable, les journaux, taxes et devises avec les référents DigiPlus. Importer ensuite les tiers et produits, puis les documents qui les référencent. Pour les écritures, les soldes d’ouverture et les factures ouvertes, convenir du traitement des doublons et de la date d’arrêté.
4. Transformer les références stables de l’ancien logiciel en ID externes uniques par objet. Utiliser ces ID pour relier les lignes aux tiers, produits et documents. Dans l’écran d’import Odoo, vérifier le mappage puis lancer **Tester** avant **Importer**. Réimporter un échantillon avec les mêmes ID et contrôler que le nombre de fiches reste identique. [Import et export dans Odoo](https://www.odoo.com/documentation/20.0/fr/applications/essentials/export_import_data.html)
5. Comparer les volumes source et cible, les rejets, les liens entre documents, les montants par société et devise, les soldes clients et fournisseurs et un échantillon de pièces jointes. Faire valider chaque écart expliqué par le référent concerné.

Pour chaque lot, relever le fichier, l’objet Odoo, les identifiants utilisés, le nombre de lignes attendues, importées et rejetées, ainsi que les totaux avant et après. Joindre le résultat du rapprochement au dossier de recette.

## Restaurer une sauvegarde et tester le retour arrière

La recette locale sert à tester la sauvegarde sur une base fictive ou une copie autorisée. Les commandes suivantes utilisent `tenant_digiplus_recette` comme source et une deuxième pile avec des volumes propres comme destination. Utiliser un nom de base destination disponible pour chaque essai.

```powershell
$restauration = @('-d', 'Ubuntu', '--exec', 'env', 'ODOO_RECETTE_PORT=8071', 'docker', 'compose', '-p', 'multitenant-erp-restauration', '-f', 'compose.yaml', '-f', 'compose.recette.yaml')
wsl.exe @restauration up -d --build --wait
if ($LASTEXITCODE -ne 0) { throw 'Demarrage de la restauration en echec.' }

$archive = "digiplus-recette-$(Get-Date -Format yyyyMMdd-HHmmss-fff).zip"
wsl.exe @recette exec -T odoo /entrypoint.sh odoo db dump tenant_digiplus_recette "/tmp/$archive"
if ($LASTEXITCODE -ne 0) { throw 'Export Odoo en echec.' }
wsl.exe @recette cp "odoo:/tmp/$archive" "backups/$archive"
if ($LASTEXITCODE -ne 0) { throw 'Copie de la sauvegarde en echec.' }
```

Pour valider la sauvegarde externe, stocker l’archive sur le support externe autorisé, puis récupérer une copie dans `backups/`. Comparer son empreinte avec celle de l’archive exportée à l’aide de `Get-FileHash`.

```powershell
wsl.exe @restauration cp "backups/$archive" "odoo:/tmp/$archive"
if ($LASTEXITCODE -ne 0) { throw 'Copie vers la restauration en echec.' }
wsl.exe @restauration exec -T odoo /entrypoint.sh odoo db load tenant_digiplus_restauree "/tmp/$archive" --neutralize
if ($LASTEXITCODE -ne 0) { throw 'Restauration Odoo en echec.' }
```

Ouvrir [Odoo Restauration](http://localhost:8071). Vérifier la connexion, la neutralisation, les volumes et totaux de référence et l’ouverture d’une pièce jointe. Enregistrer la date de l’archive, la durée de restauration, la version de l’image et le résultat. [Bases neutralisées dans Odoo](https://www.odoo.com/documentation/20.0/fr/administration/neutralized_database.html)

Pour la bascule réelle, convenir de la fenêtre et du responsable de décision. Geler les écritures à l’heure retenue, conserver une sauvegarde de la base et de ses pièces jointes, ainsi que les versions des images, modules et configurations utilisées. Après la reprise finale, refaire les rapprochements et les parcours critiques. Si le responsable déclenche le retour arrière, suspendre les écritures, préserver les opérations intervenues depuis la bascule, remettre en service l’environnement précédent à partir du point validé et faire décider du traitement de ces opérations avant réouverture.

## Vérifier la production

- Contrôler HTTPS, le filtrage par domaine sur une base unique, l’indisponibilité du gestionnaire de bases public et l’accès privé à PostgreSQL. Tester les autorisations d’un utilisateur de chaque tenant.
- Vérifier les comptes techniques, le stockage des secrets, les sauvegardes hors de l’hôte et la capacité à restaurer dans le délai convenu. [Configuration d’un serveur Odoo](https://www.odoo.com/documentation/saas-20.1/administration/on_premise/deploy.html)
- Relever l’édition et les modules retenus pour les abonnements, le support et la comptabilité. Vérifier que leurs fonctions couvrent les parcours DigiPlus avant de valider les lots associés. [Comparatif des éditions Odoo](https://www.odoo.com/page/editions)

## Exécuter la recette métier et former les utilisateurs

Pour chaque scénario, noter la date, la base, le rôle utilisé, les identifiants des enregistrements et le résultat. Les valeurs et destinataires de test doivent être fictifs.

| Domaine | Parcours attendu |
| --- | --- |
| CRM, devis et commandes | Créer un prospect, le convertir, préparer un devis, confirmer la commande et vérifier la fiche client liée. |
| Facturation et comptabilité | Émettre la facture, comparer lignes, taxes et totaux, enregistrer un règlement de test et contrôler les écritures et le lettrage. |
| Projets et feuilles de temps | Créer une tâche, saisir du temps avec un employé autorisé et comparer le total au temps saisi et au temps facturable. |
| Contrats et abonnements | Créer un contrat, vérifier une échéance, générer la facture récurrente de test et contrôler la clôture. |
| Support et personnel | Créer, affecter et clôturer un ticket. Vérifier l’accès à une fiche employé avec les rôles RH et métier. |
| Documents DigiPlus | Comparer devis et factures PDF à la charte fournie, y compris le logo, les coordonnées et les mentions attendues. |
| Rôles et permissions | Tester une action autorisée et une action refusée par rôle. Contrôler l’accès aux données d’un autre tenant. |
| Notifications et e-mails | Vérifier les notifications internes, puis contrôler l’envoi et la réception dans un environnement de recette avec une boîte de test dédiée. |
| Tableaux de bord | Comparer les indicateurs et leurs filtres à une liste ou à un export de référence sur la même période. |

Pour la formation, faire exécuter les parcours propres à chaque rôle par les utilisateurs concernés. Remettre ce guide, les procédures validées et les contacts de support. Conserver les présences, questions et actions restantes, puis soumettre les résultats à la direction pour décision de mise en service.
