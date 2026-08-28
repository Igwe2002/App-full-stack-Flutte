# Full-stack App — Flutter + DummyJSON + Riverpod

Application Flutter connectée à une **vraie API REST** (DummyJSON),
avec authentification JWT, cache local (Hive), mode hors-ligne,
gestion d'erreurs réseau, et architecture en couches (Clean /
Feature-First).

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [API utilisée](#api-utilisée)
- [Architecture](#architecture)
- [Authentification & refresh token](#authentification--refresh-token)
- [Cache local & mode hors-ligne](#cache-local--mode-hors-ligne)
- [Gestion des erreurs](#gestion-des-erreurs)
- [Tests unitaires](#tests-unitaires)
- [Configuration du projet](#configuration-du-projet)
- [Limitations connues](#limitations-connues)

## Fonctionnalités

- **Authentification** : login (JWT), inscription (simulée), déconnexion,
  restauration automatique de session au démarrage.
- **3 écrans de données réelles** issues de l'API : Produits (liste +
  détail), Citations (liste), Articles (liste) — plus un écran Profil
  qui affiche l'utilisateur authentifié (`GET /auth/me`).
- **Cache local** avec Hive pour chaque ressource.
- **Mode hors-ligne** : si le réseau échoue, les données mises en cache
  lors du dernier chargement réussi sont affichées, avec une bannière
  d'avertissement.
- **Gestion d'erreurs réseau** avec messages utilisateur clairs et
  bouton "Réessayer".

## API utilisée

[**DummyJSON**](https://dummyjson.com/docs) — API REST publique,
gratuite, **sans clé API à configurer**. Elle a été choisie car elle
fournit à la fois :
- de l'authentification complète (login, tokens JWT, refresh token,
  utilisateur courant),
- plusieurs ressources de données indépendantes (products, quotes,
  posts...),

ce qui permet de démontrer une architecture complète (auth + data +
cache) sans avoir à héberger un backend séparément.

Endpoints utilisés :

| Endpoint | Usage |
|---|---|
| `POST /auth/login` | Connexion, retourne `accessToken` + `refreshToken` |
| `GET /auth/me` | Utilisateur courant (protégé par token) |
| `POST /auth/refresh` | Renouvellement du token |
| `POST /users/add` | Inscription (simulée, voir limitations) |
| `GET /products` | Liste des produits |
| `GET /products/:id` | Détail d'un produit |
| `GET /quotes` | Liste de citations |
| `GET /posts` | Liste d'articles |

## Architecture

Architecture **Feature-First**, chaque feature étant elle-même
découpée en 3 couches (Clean Architecture) :

```
lib/
 ├─ core/                        # Transverse à toutes les features
 │   ├─ constants/                 (URLs de l'API)
 │   ├─ errors/                    (hiérarchie d'exceptions applicatives)
 │   ├─ network/                   (Dio, intercepteur d'auth, guard d'erreurs)
 │   └─ storage/                   (tokens SharedPreferences, Hive)
 │
 ├─ features/
 │   ├─ auth/
 │   │   ├─ data/                  (models JSON, datasource Dio, repository impl)
 │   │   ├─ domain/                (entité AuthUser, interface AuthRepository)
 │   │   └─ presentation/          (AuthController Riverpod, écrans login/register)
 │   ├─ products/                  (même découpage : data / domain / presentation)
 │   ├─ quotes/                    (idem)
 │   └─ posts/                     (idem)
 │
 ├─ presentation/                (écrans transverses : shell de nav, profil)
 ├─ shared/widgets/              (bannière hors-ligne, vue d'erreur réutilisable)
 ├─ app.dart                     (bascule Login / HomeShell selon l'auth)
 └─ main.dart                    (init Hive, lance l'app)
```

**Règle de dépendance** : `presentation` ne connaît que les interfaces
du `domain` (`AuthRepository`, `ProductRepository`...), jamais les
implémentations concrètes de `data`. C'est Riverpod qui fait
l'injection de dépendance : chaque `Provider` construit l'implémentation
concrète et l'expose via son type abstrait.

```dart
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    ref.watch(productRemoteDataSourceProvider),
    ref.watch(productLocalDataSourceProvider),
  );
});
```

### Repository pattern

Chaque feature de données a un repository qui orchestre une
datasource **distante** (Dio) et une datasource **locale** (Hive) :

```dart
Future<CachedResult<List<Product>>> getProducts() async {
  try {
    final models = await remoteDataSource.fetchProducts();
    await localDataSource.cacheProducts(models);      // met à jour le cache
    return CachedResult(models.map((m) => m.toEntity()).toList(), isFromCache: false);
  } on NetworkException {
    final cached = localDataSource.getCachedProducts();
    if (cached.isEmpty) rethrow;                        // rien à montrer
    return CachedResult(cached.map((m) => m.toEntity()).toList(), isFromCache: true);
  }
  // Une ServerException (400/500...) n'est PAS interceptée ici :
  // ce n'est pas un problème réseau, l'utilisateur doit voir l'erreur réelle.
}
```

## Authentification & refresh token

`AuthInterceptor` (dans `core/network/auth_interceptor.dart`) est
ajouté à l'instance Dio partagée par toute l'app :

1. **Injection du token** : chaque requête sortante reçoit
   automatiquement l'en-tête `Authorization: Bearer <token>` s'il y en
   a un en cache local.
2. **Refresh automatique** : si une requête échoue avec `401`, l'
   intercepteur appelle `POST /auth/refresh` avec le refresh token
   stocké, sauvegarde les nouveaux tokens, puis **rejoue automatiquement**
   la requête initiale. L'appelant ne voit jamais l'échec 401 initial.
3. Si le refresh échoue aussi (refresh token expiré), l'utilisateur est
   automatiquement déconnecté (`AuthController.logout()`), le
   ramenant à l'écran de connexion.

Le refresh utilise une **instance Dio séparée**, sans cet intercepteur,
pour éviter une boucle infinie si l'appel de refresh échoue lui-même
avec un 401.

## Cache local & mode hors-ligne

Chaque ressource (`products`, `quotes`, `posts`) a sa propre **box
Hive**, initialisée dans `core/storage/hive_service.dart`. Les données
sont stockées directement sous forme de `List<Map>` (via
`toJson()`/`fromJson()`), ce qui évite d'avoir à générer des
`TypeAdapter` avec `build_runner` — Hive gère nativement les types
primitifs et les collections.

Le mode hors-ligne est **réactif** plutôt que basé sur une détection
de connectivité préalable : chaque repository essaie d'abord le
réseau, et ne se replie sur le cache qu'en cas d'échec réseau avéré
(`NetworkException`). Le résultat (`CachedResult<T>`) indique à l'UI
si les données affichées viennent du cache, pour afficher la bannière
"Mode hors-ligne".

## Gestion des erreurs

Toutes les erreurs Dio sont interceptées une seule fois, dans
`core/network/network_exceptions.dart` (`guardDioCall`), et converties
en exceptions applicatives typées :

- `NetworkException` — pas de connexion / timeout → repli sur le cache
- `ServerException` — erreur HTTP (400, 500...) → message affiché à l'utilisateur
- `UnauthorizedException` — 401 non récupérable → déconnexion forcée

Chaque écran affiche l'état d'erreur via le widget partagé `ErrorView`
(message + bouton "Réessayer" qui invalide le provider concerné).

## Tests unitaires

7 tests unitaires sur la couche repository (`test/features/...`),
utilisant [mocktail](https://pub.dev/packages/mocktail) pour mocker
les datasources (aucun appel réseau réel dans les tests) :

- `auth_repository_impl_test.dart` (3 tests) : login réussi + sauvegarde
  des tokens, login échoué sans sauvegarde de token, pas d'appel API si
  aucune session stockée.
- `product_repository_impl_test.dart` (4 tests) : succès réseau + mise
  en cache, repli sur le cache hors-ligne, échec si hors-ligne et cache
  vide, propagation d'une erreur serveur sans toucher au cache.

```bash
flutter test
```

## Configuration du projet

Aucune clé API n'est nécessaire (DummyJSON est entièrement public).

```bash
flutter pub get
flutter run
```

Pour se connecter, utiliser un compte de démonstration DummyJSON
(pré-rempli dans le formulaire de connexion) :

```
username: emilys
password: emilyspass
```

D'autres comptes sont listés sur https://dummyjson.com/users.

## Limitations connues

- **L'inscription est simulée** : `POST /users/add` sur DummyJSON
  renvoie une réponse de succès avec un nouvel id, mais **ne persiste
  rien côté serveur**. Un compte "créé" via l'écran d'inscription ne
  pourra donc pas servir à se connecter ensuite — l'app en informe
  explicitement l'utilisateur après l'inscription. C'est une limitation
  assumée de l'API de démonstration gratuite utilisée, pas un bug de
  l'application.
- Les tokens sont stockés via `SharedPreferences` par simplicité ; en
  production, on utiliserait un stockage chiffré comme
  `flutter_secure_storage`.
