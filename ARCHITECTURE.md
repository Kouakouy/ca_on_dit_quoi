# Architecture mobile

`lib/app` configure le thème et la navigation. `lib/core` centralise le transport HTTP, le stockage sécurisé et les composants communs. `lib/features` regroupe les écrans, modèles et accès aux données par fonctionnalité.

## Parties officielles

1. Le mobile conserve le jeton joueur dans le trousseau natif et ouvre une session avec une clé d’idempotence pour les parties standard.
2. Il affiche la question active reçue de l’API et calcule le compte à rebours à partir de l’heure de fin fournie par le serveur. L’en-tête HTTP `Date` ajuste le décalage avec l’horloge de l’appareil.
3. Il conserve l’identifiant de partie et la soumission en cours avant d’envoyer le choix ou l’expiration. Après une coupure, la même soumission peut être rejouée.
4. La correction et la prochaine question arrivent ensemble. Le compte à rebours de la nouvelle question est déjà engagé côté serveur.
5. Après la dernière correction, l’application récupère le résultat officiel et actualise le profil. Le serveur attribue le score, l’XP et les badges.

## Entraînement sans connexion

Drift conserve les corrections des questions texte déjà traitées, avec leurs options et l’explication. L’entraînement propose jusqu’aux dix dernières corrections. L’exercice et son bilan restent sur l’appareil. Les questions avec média nécessitent actuellement la connexion de la partie officielle.
