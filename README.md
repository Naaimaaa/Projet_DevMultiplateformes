# Projet_DevMultiplateformes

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
