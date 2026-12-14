# Projet_DevMultiplateformes — Climat & Énergie

Application multi-plateforme développée avec **Flutter** permettant d'analyser l'évolution du climat local, de simuler la production d'une installation photovoltaïque, d'évaluer sa rentabilité financière et de suivre les détections satellites de feux de forêt autour d'un lieu choisi.

---

## 1. Présentation et composantes de l'application

Le projet (`climat_energie_app`) repose sur la gestion d'état **Provider** et s'organise autour d'un socle commun et de quatre fonctionnalités principales :

- **Socle partagé (`lib/socle/`)** : gestion du lieu actif et des favoris (`FournisseurLieu`), récupération et mise en cache locale des données météorologiques (`SharedPreferences`, validité de 30 jours), carte interactive OpenStreetMap (`flutter_map`) et vues d'état génériques.
- **Évolution du climat (`evolution_climat/`)** : visualisation de l'historique des températures moyennes annuelles et mensuelles sur le lieu sélectionné (`fl_chart`).
- **Production photovoltaïque (`production_solaire/`)** : dimensionnement d'une installation (surface en $\text{m}^2$ ou puissance crête en $\text{kWc}$) et calcul de la production mensuelle et annuelle à partir de l'irradiance locale.
- **Rentabilité financière (`rentabilite/`)** : simulation de l'investissement initial, des économies d'autoconsommation, des revenus de revente du surplus et du temps de retour sur investissement sur un horizon ajustable de **10 à 40 ans**.
- **Feux de forêt par satellite (`feux_foret/`)** : recherche et affichage cartographique des détections actives dans un périmètre autour du lieu sélectionné.
- **Paramètres (`parametres/`)** : configuration locale de la clé API NASA FIRMS.

---

## 2. Lancer l'application

### Prérequis
- **Flutter SDK** (Dart `^3.13.4`)
- Un émulateur/appareil Android ou un navigateur Web (Chrome/Edge)

### Installation des dépendances et démarrage
```bash
cd climat_energie_app
flutter pub get
```

1. **Lister les identifiants des appareils disponibles** :
   ```bash
   flutter devices
   ```
2. **Lancer sur Android** (remplacer `emulator-5554` par l'ID de l'appareil affiché par `flutter devices`) :
   ```bash
   flutter run -d emulator-5554
   ```
3. **Lancer sur Web** (Chrome ou Edge) :
   ```bash
   flutter run -d chrome
   # ou
   flutter run -d edge
   ```

### Exécution des tests unitaires
```bash
flutter test
```

---

## 3. Clé API NASA FIRMS

La clé API NASA FIRMS permet de récupérer les données pour les détections de feux. Deux possibilités ont été implémentées (la clé enregistrée dans l'application étant prioritaire sur la clé par défaut) :

1. **Saisie manuelle dans l'application** : renseigner la clé dans l'onglet **Paramètres** ; elle est stockée localement sur l'appareil via `SharedPreferences`.
2. **Injection au lancement / à la compilation** (utilisée comme clé de secours via `CLE_FIRMS` si aucune clé n'est enregistrée en local) :
   - **En ligne de commande sur Android** :
     ```bash
     flutter run -d emulator-5554 --dart-define=CLE_FIRMS=LA_CLE
     ```
   - **En ligne de commande sur Web (Chrome)** :
     ```bash
     flutter run -d chrome --dart-define=CLE_FIRMS=LA_CLE
     ```
   - **Depuis Android Studio** : sélectionner l'appareil cible (émulateur Android ou *Chrome (web)*) dans la barre d'outils, ouvrir *Run / Edit Configurations...* et ajouter `--dart-define=CLE_FIRMS=LA_CLE` dans le champ **Additional run args**.

---

## 4. Liste des APIs utilisées

| API / Service | Rôle dans l'application | Clé requise |
| :--- | :--- | :--- |
| **NASA POWER** (`/temporal/monthly/point`) | Récupération des moyennes mensuelles et annuelles historiques de température à 2 m (`T2M`, en °C) et d'irradiance globale horizontale (`ALLSKY_SFC_SW_DWN`, en $\text{kWh/m}^2/\text{jour}$) depuis 1981 (cache local de 30 jours, valeurs manquantes `-999` filtrées). | Non |
| **OpenStreetMap / Nominatim** | Géocodage direct et inversé (recherche de lieux/coordonnées) et affichage des fonds de carte (`flutter_map`). | Non |
| **data.gouv.fr / CRE** | Récupération du Tarif Bleu réglementé d'achat de l'électricité (TTC) pour le calcul des économies d'autoconsommation. | Non |
| **NASA FIRMS** | Disponibilité des capteurs (`VIIRS_NOAA20_NRT` / `VIIRS_NOAA20_SP`) et détection satellite des feux de forêt actifs. | Oui (`CLE_FIRMS`) |

---

## 5. Hypothèses retenues dans les calculs

### 5.1 Production photovoltaïque (`CalculateurSolaire`)

- **Rendement des panneaux** : $\eta_{\text{panneau}} = 20\,\%$ ($0{,}20\text{ kWc/m}^2$), soit $5\text{ m}^2$ par $\text{kWc}$ installé :
  $$P_{\text{crête}} (\text{kWc}) = S (\text{m}^2) \times 0{,}20$$
- **Ratio de performance (pertes système)** : $PR = 80\,\%$ ($0{,}80$) retenu par défaut pour modéliser les pertes onduleur, câblage, température et encrassement.
- **Production mensuelle et annuelle** :
  $$\text{Production}_{\text{mois}} (\text{kWh}) = P_{\text{crête}} \times H_{\text{mois}} \times PR \times N_{\text{jours}}$$
  où $H_{\text{mois}}$ est l'irradiance moyenne du mois sur l'historique NASA POWER et $N_{\text{jours}}$ la durée moyenne du mois ($28{,}25$ jours retenus pour février afin d'intégrer les années bissextiles).
- **Installation par défaut** : $15\text{ m}^2$, soit $3{,}0\text{ kWc}$.

### 5.2 Rentabilité financière et valeurs de référence (`CalculateurRentabilite` & `ConstantesSolaires`)

- **Répartition autoconsommation / surplus** : **$70\,\%$** d'autoconsommation par défaut (valorisée au tarif d'achat TTC) et **$30\,\%$** de surplus revendu sur le réseau.
- **Horizon de projection** : **25 ans** par défaut (correspondant à la durée de vie opérationnelle standard garantie par les fabricants de panneaux), ajustable entre **10 et 40 ans**.
- **Tarifs et coûts de référence (datés de février 2026)** :

| Paramètre | Valeur retenue | Date de référence | Justification / Source |
| :--- | :--- | :--- | :--- |
| **Tarif d'achat CRE de secours** (Tarif Bleu TTC) | **$0{,}2016\text{ €/kWh}$** | Février 2026 | Tarif réglementé de vente de l'électricité (option Base 6 kVA) issu de la grille CRE / data.gouv.fr après la baisse tarifaire d'environ $15\,\%$ au 1er février 2025 et stabilisée au 1er février 2026. Utilisé uniquement en repli si l'API data.gouv.fr est inaccessible. |
| **Tarif de rachat du surplus** (EDF OA $\le 9\text{ kWc}$) | **$0{,}0110\text{ €/kWh}$** ($1{,}1\text{ c€/kWh}$ HT) | 19 juin 2026 | Tarif d'obligation d'achat fixé par le nouvel arrêté tarifaire photovoltaïque du 19 juin 2026 pour les installations résidentielles en vente de surplus $\le 9\text{ kWc}$. Modifiable dans l'application (plafonné à $2{,}0\text{ €/kWh}$). |
| **Coût moyen d'installation** | **$2\,500\text{ €/kWc}$** | Référence 2025-2026 | Coût moyen constaté en France métropolitaine (pose comprise, hors aides) pour une installation résidentielle en toiture de $3$ à $6\text{ kWc}$ (soit $7\,500\text{ €}$ pour $3\text{ kWc}$, modifiable par l'utilisateur). |

### 5.3 Calcul du rectangle géographique pour les feux de forêt (`CalculateurFeux`)

Les explications et formules suivantes ont été récupérées depuis la source suivante :  
https://www.w3tutorials.net/blog/simple-calculations-for-working-with-lat-lon-and-km-distance/

La circonférence de la Terre à l'équateur est d'environ 40 075 km. En considérant la Terre comme une sphère, on divise cette valeur par 360° pour avoir la distance d'un degré de latitude : `40075 / 360 = 111.32 km`.

On peut alors convertir les km en degrés de latitude en divisant par `111.32`, ce qui donne la formule :
```text
ecartLatitude = N / 111.32
```
avec `N` étant la distance en km.

Pour calculer l'écart de longitude, il faut prendre en compte le fait que les lignes de longitude se rapprochent les unes des autres lorsque l'on se rapproche des pôles. La distance d'un degré de longitude se calcule par rapport au cosinus de la latitude en radians, avec la formule :
```text
ecartLongitude = N / (111.32 * cos(latitude))
```
avec `N` étant la distance en km.

Dans notre application, `N` est fixée à **50 km**.

La longitude permet de mesurer la position d'un point horizontalement (est-ouest), et la latitude permet de mesurer la position d'un point verticalement (nord-sud).

On peut ensuite calculer les limites du rectangle à partir des coordonnées du lieu sélectionné :

- `nord = latitude + ecartLatitude`
- `sud = latitude - ecartLatitude`
- `est = longitude + ecartLongitude`
- `ouest = longitude - ecartLongitude`

Cette méthode est approximative et ne gère pas les cas particuliers pour les lieux proches des pôles.