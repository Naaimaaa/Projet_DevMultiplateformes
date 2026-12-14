# Projet_DevMultiplateformes

## Fonctionnalité 2 : Production photovoltaïque

### Récupération et mise en cache des données solaires (NASA POWER)

Les données météorologiques et solaires proviennent de l'API **NASA POWER** (`/temporal/monthly/point`), qui fournit les moyennes mensuelles et annuelles historiques d'irradiance globale horizontale (`ALLSKY_SFC_SW_DWN`, en $\text{kWh/m}^2/\text{jour}$) et de température à 2 m (`T2M`, en °C).

- **Filtrage des valeurs manquantes** : l'API renvoie `-999` lorsqu'une mesure est indisponible ; ces valeurs sont écartées lors du parsing.
- **Mise en cache locale (`SharedPreferences`)** : les relevés d'un lieu sont sérialisés en JSON avec leur date de récupération afin d'éviter des appels réseau répétés lors de la navigation ou de l'ajustement des paramètres de simulation, tout en permettant un rafraîchissement manuel.

### Modèle de calcul de la production électrique

À partir des relevés mensuels d'irradiance moyenne du lieu sélectionné, la production mensuelle (en $\text{kWh}$) est estimée mois par mois avec la formule :

$$\text{Production}_{\text{mois}} = P_{\text{crête}} \times H_{\text{mois}} \times PR \times N_{\text{jours}}$$

avec :
- $P_{\text{crête}}$ : puissance crête de l'installation en $\text{kWc}$ (saisie directement ou convertie depuis la surface de panneaux via le rendement nominal),
- $H_{\text{mois}}$ : irradiance solaire moyenne du mois ($\text{kWh/m}^2/\text{jour}$),
- $PR$ : ratio de performance de l'installation (prenant en compte les pertes onduleur, câblage, température et ombrage),
- $N_{\text{jours}}$ : nombre moyen de jours du mois (avec $28{,}25$ jours pour février afin d'intégrer les années bissextiles).

La production annuelle correspond à la somme des 12 mois, et le productible spécifique ($\text{kWh/kWc/an}$) est obtenu en divisant la production annuelle par la puissance crête installée.

---

## Fonctionnalité 3 : Rentabilité financière et amortissement

### Tarifs électriques (achat et revente du surplus)

- **Tarif d'achat de l'électricité (Tarif Bleu réglementé / CRE)** : récupéré dynamiquement depuis les données ouvertes publiques (avec mécanisme de repli sur une valeur de référence locale en cas d'indisponibilité réseau ou API, et indication explicite de la source à l'utilisateur).
- **Tarif de rachat du surplus (EDF Obligation d'Achat)** : initialisé au tarif réglementaire par défaut, avec possibilité pour l'utilisateur de saisir un tarif personnalisé (borné à $2{,}0\text{ €/kWh}$ et arrondi à 4 décimales) ou de revenir au tarif par défaut en un clic.

### Modélisation économique sur un horizon ajustable (10 à 40 ans)

L'utilisateur peut ajuster le coût d'installation (ou utiliser l'estimation automatique selon la puissance), la part d'autoconsommation, le taux d'inflation annuel du prix de l'électricité, la dégradation annuelle des panneaux ainsi que l'horizon de projection (de **10 à 40 ans**).

Pour chaque année $n$ de la projection :
1. **Production annuelle dégradée** : la production initiale diminue chaque année selon le taux de dégradation des panneaux.
2. **Répartition autoconsommation / surplus** : la production est ventilée entre l'énergie autoconsommée (valorisée au tarif d'achat indexé sur l'inflation) et le surplus injecté sur le réseau (valorisé au tarif de rachat).
3. **Bilan et retour sur investissement** : les gains annuels sont cumulés à partir de l'investissement initial ($-\text{Coût}_{\text{installation}}$ à l'année $0$) pour déterminer l'année d'amortissement (point mort) et afficher l'évolution du bilan net via un graphique interactif.

## Clé  FIRMS

La clé API NASA FIRMS permet de récupérer les données pour les détections de feux.

Nous avons implémenté deux possibilités pour cette clé :
- saisir la clé manuellement dans l'onglet paramètres de l'application, la clé sera stocké dans sharedpreferences, donc en local sur l'appareil de l'utilisateur
- donner la clé au moment de la compilation : `flutter run -d chrome --dart-define=CLE_FIRMS=LA_CLE`

## Fonctionnalité 4 : les feux de fôret détectés par satellite

#### Calcul du rectangle géographique

Les explications et formules suivantes ont été récupérées depuis la source suivante : 
https://www.w3tutorials.net/blog/simple-calculations-for-working-with-lat-lon-and-km-distance/

La circonférence de la Terre à l'équateur est d'environ 40 075 km. En considérant la Terre comme une sphère, on divise cette valeur par 360° pour avoir la distance d'un degré de latitude : 40075/360 = 111.32 km

On peut alors convertir les km en degrés de latitude en divisant par 111.32, ce qui donne la formule : ecartLatitude = N/111.32 avec N étant la distance en km. 

Pour calculer l'écart de longitude, il faut prendre en compte le fait que les lignes de longitude se rapprochent les unes des autres lorsque l'on se rapproche des pôles. 
La distance d'un degré de longitude se calcule par rapport au cosinus de la latitude en radians, avec la formule : ecartLongitude = N / (111.32*cos(latitude)) avec N étant la distance en km. 

Dans notre application N est fixée à 50km.

La longitude permet de mesurer la position d'un point horizontalement (est-ouest), et la latitude permet de mesurer la position d'un point verticalement (nord-sud).

On peut ensuite calculer les limites du rectangle à partir des coordonnées du lieu sélectionné :

- nord = latitude + ecartLatitude
- sud = latitude - ecartLatitude
- est = longitude + ecartLongitude 
- ouest = longitude - ecartLongitude

Cette méthode est approximative et ne gère pas les cas particuliers pour les lieux proches des pôles.
