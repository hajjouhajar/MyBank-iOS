# MyBank iOS – Application bancaire mobile de démonstration

**MyBank** est une application iOS bancaire de démonstration développée en **Swift** et **SwiftUI**, structurée selon une architecture **MVVM** modulaire et orientée protocoles.

> **Note** : Cette application utilise exclusivement des données fictives locales (exprimées en **MAD**) et ne réalise aucune opération bancaire réelle.

---

## Fonctionnalités principales

- **Authentification** : connexion avec identifiant/mot de passe de démonstration, validation des champs, gestion des erreurs, stockage sécurisé du token de session dans le **Keychain** et authentification biométrique (**Face ID / Touch ID** via `LocalAuthentication`).
- **Tableau de bord** : solde total, numéro de compte partiellement masqué, carte bancaire virtuelle, raccourcis rapides et dernières opérations.
- **Gestion des comptes** : liste des comptes (Courant, Épargne, Pro), détail d'un compte et historique des opérations associées.
- **Suivi des transactions** : recherche par libellé, filtrage par catégorie, affichage détaillé (statut, référence, type débit/crédit).
- **Virements simulés** : sélection du compte source, choix d'un bénéficiaire ou saisie manuelle, validation du solde disponible, écran de confirmation et reçu. La simulation met à jour le solde local et ajoute l'opération à l'historique.
- **Profil & Sécurité** : informations utilisateur, activation/désactivation de la biométrie et déconnexion.

---

## Technologies utilisées

- **Swift / SwiftUI**
- **MVVM** + **Protocol-Oriented Dependency Injection**
- **URLSession**, **Codable**, **async/await** (`APIService` générique prêt pour un backend REST)
- **Security (Keychain)** (`KeychainService`)
- **LocalAuthentication** (`BiometricService`)
- **XCTest** (tests unitaires des ViewModels)

---

## Architecture du projet

```text
MyBank/
├── App/               # Point d'entrée et AppCoordinator
├── Models/            # Modèles Codable (User, BankAccount, Transaction, Beneficiary, Transfer)
├── Services/          # Couche réseau, Keychain, Biométrie, Services métier & MockDataStore
├── ViewModels/        # Logique de présentation et gestion d'états
├── Views/             # Écrans SwiftUI et composants réutilisables
├── Utilities/         # Constantes, validateurs, extensions (MAD, masquage, dates)
└── Tests/             # Tests unitaires XCTest et mocks isolés
```

---

## Exécution sur macOS / Xcode

1. Ouvrir **Xcode** sur macOS et créer un nouveau projet **iOS App (SwiftUI)** nommé `MyBank`.
2. Importer les dossiers `App/`, `Models/`, `Services/`, `ViewModels/`, `Views/` et `Utilities/` dans la cible principale `MyBank`.
3. Importer le dossier `Tests/` dans la cible de tests unitaires `MyBankTests`.
4. Dans **Signing & Capabilities**, vérifier l'activation de **Keychain Sharing** si nécessaire, et ajouter `NSFaceIDUsageDescription` dans `Info.plist` pour Face ID.
5. Lancer l'application sur simulateur iPhone (`Cmd + R`) et exécuter les tests (`Cmd + U`).

### Identifiants de démonstration
- **E-mail** : `demo@mybank.ma`
- **Mot de passe** : `Password123!`
