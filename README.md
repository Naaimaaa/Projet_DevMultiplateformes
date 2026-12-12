# Projet_DevMultiplateformes

## Clé  FIRMS

La clé API NASA FIRMS permet de récupérer les données pour les détections de feux.

Nous avons implémenté deux possibilités pour cette clé :
- saisir la clé manuellement dans l'onglet paramètres de l'application, la clé sera stocké dans sharedpreferences, donc en local sur l'appareil de l'utilisateur
- donner la clé au moment de la compilation : `flutter run -d chrome --dart-define=CLE_FIRMS=LA_CLE`

