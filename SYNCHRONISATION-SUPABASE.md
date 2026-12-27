# Activer la synchronisation entre Axel et Marine

Cette version utilise Supabase. La synchronisation ne fonctionne qu'après la configuration ci-dessous.

## 1. Créer le projet Supabase
1. Ouvrir https://supabase.com/ et créer un compte/projet (offre gratuite possible).
2. Choisir une région européenne proche (par exemple Paris ou Frankfurt si proposée).
3. Dans Project Settings > API, copier :
   - Project URL
   - Publishable key (ou anon public key selon l'interface)
4. Ne jamais utiliser la `service_role` / secret key dans l'application.

## 2. Créer la table et la fonction sécurisée
1. Dans le projet, ouvrir SQL Editor > New query.
2. Ouvrir le fichier `supabase-setup.sql` fourni avec cette archive.
3. Copier tout le SQL, le coller dans SQL Editor et cliquer Run.
4. Le script crée une table dont l'accès direct est bloqué par RLS et une fonction RPC qui vérifie le mot de passe de votre espace partagé.

## 3. Publier l'application
Envoyer le contenu de cette archive à la racine du dépôt GitHub Pages existant :
- index.html
- manifest.webmanifest
- sw.js
- dossier icons/
- supabase-setup.sql (facultatif, utile à garder)
Puis attendre le déploiement GitHub Pages.

## 4. Connecter le premier téléphone
1. Ouvrir l'application installée.
2. Aller dans « Partager / données » puis « Synchronisation entre vos deux téléphones ».
3. Coller le Project URL et la clé publique Supabase.
4. Cliquer « Générer l'espace et le mot de passe ».
5. Conserver ces identifiants : ils constituent votre espace commun.
6. Cliquer « Enregistrer et connecter ». Le premier téléphone crée l'espace partagé et y envoie ses données locales.

## 5. Connecter le deuxième téléphone
1. Ouvrir la même application installée sur le téléphone de Marine.
2. Dans les champs de synchronisation, saisir le même Project URL, la même clé publique, le même identifiant d'espace et le même mot de passe.
3. Cliquer « Enregistrer et connecter ».
4. Les données locales et distantes sont fusionnées. Les changements sont ensuite synchronisés automatiquement.

## Fonctionnement
- Les changements sont envoyés après environ une seconde.
- L'application vérifie les changements distants environ toutes les 12 secondes.
- Les coches et notes sont fusionnées par date de modification ; les entrées de suivi sont fusionnées et les suppressions de lignes de suivi sont propagées.
- En cas de coupure Internet, les changements restent en local et sont synchronisés au retour de la connexion.
- Chaque téléphone garde également sa sauvegarde locale.
- Gardez l'export JSON comme sauvegarde de secours.

## Sécurité et limites
- La clé publique Supabase est prévue pour être utilisée dans une application web. Elle ne donne pas, à elle seule, accès à la table : RLS bloque l'accès direct et la fonction RPC vérifie le secret de votre espace.
- Utilisez un mot de passe long généré par l'application et ne le partagez qu'entre vous.
- Ne publiez jamais de clé `service_role`.
- Cette version synchronise un espace commun à deux appareils. Elle n'a pas de comptes utilisateurs individuels ni d'historique détaillé des modifications.
