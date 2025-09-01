# Payment Manager API - Laravel Backend

## Description

API REST Laravel pour la gestion des paiements réguliers (électricité, internet, eau, loyers, etc.) avec authentification JWT.

## Fonctionnalités

### ✅ Authentification
- **Inscription et connexion** avec email/mot de passe
- **Authentification JWT** sécurisée
- **Gestion des tokens** (refresh, logout)
- **Protection des routes** avec middleware

### ✅ Dashboard
- **Solde utilisateur** en temps réel
- **Statistiques des paiements** (ce mois, total)
- **Paiements récents** avec types
- **Graphiques mensuels** des dépenses
- **Répartition par types** de paiement

### ✅ Gestion des paiements
- **Création de paiements** avec upload de fichiers
- **Historique complet** avec filtres (date, type, statut)
- **API de paiement simulée** (mock) avec 90% de succès
- **Statuts**: pending, completed, failed, cancelled
- **Annulation** des paiements en attente

### ✅ Types de paiement
- **8 types prédéfinis**: Électricité, Internet, Eau, Loyer, etc.
- **Couleurs et icônes** personnalisées
- **Gestion active/inactive**

## Stack technique

- **Backend**: Laravel 10 (PHP 8.2+)
- **Base de données**: MySQL/PostgreSQL
- **Authentification**: JWT (tymon/jwt-auth)
- **API**: REST JSON
- **Upload**: Fichiers PDF/images

## Installation et configuration

### Prérequis
- PHP 8.2+
- Composer
- MySQL/PostgreSQL
- Extension PHP: openssl, pdo, mbstring, tokenizer

### Installation

1. **Cloner le projet**
```bash
git clone <repository-url>
cd payment_manager_api
```

2. **Installer les dépendances**
```bash
composer install
```

3. **Configuration environnement**
```bash
cp .env.example .env
php artisan key:generate
php artisan jwt:secret
```

4. **Configurer la base de données** dans `.env`
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=payment_manager
DB_USERNAME=root
DB_PASSWORD=
```

5. **Migrations et seeders**
```bash
php artisan migrate
php artisan db:seed
```

6. **Créer le lien symbolique pour le storage**
```bash
php artisan storage:link
```

7. **Lancer le serveur**
```bash
php artisan serve
```

L'API sera disponible sur `http://localhost:8000`

## API Endpoints

### 🔓 Authentification (Public)
```
POST /api/auth/register    # Inscription
POST /api/auth/login       # Connexion
```

### 🔒 Authentification (Protégé)
```
GET  /api/auth/me          # Profil utilisateur
POST /api/auth/refresh     # Rafraîchir token
POST /api/auth/logout      # Déconnexion
```

### 🔒 Dashboard
```
GET  /api/dashboard        # Statistiques complètes
GET  /api/dashboard/balance # Solde utilisateur
```

### 🔒 Paiements
```
GET    /api/payments              # Liste avec filtres
POST   /api/payments              # Créer paiement
GET    /api/payments/{id}         # Détails paiement
PATCH  /api/payments/{id}/cancel  # Annuler paiement
```

### 🔒 Types de paiement
```
GET  /api/payment-types     # Liste des types
GET  /api/payment-types/{id} # Détails d'un type
```

### 🔓 Test
```
GET  /api/health           # Statut de l'API
```

## Exemples d'utilisation

### Inscription
```bash
curl -X POST http://localhost:8000/api/auth/register \\
  -H "Content-Type: application/json" \\
  -d '{
    "name": "John Doe",
    "email": "john@example.com", 
    "password": "password123",
    "password_confirmation": "password123"
  }'
```

### Connexion
```bash
curl -X POST http://localhost:8000/api/auth/login \\
  -H "Content-Type: application/json" \\
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### Créer un paiement
```bash
curl -X POST http://localhost:8000/api/payments \\
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \\
  -H "Content-Type: application/json" \\
  -d '{
    "payment_type_id": 1,
    "description": "Facture électricité Août 2025",
    "amount": 75000
  }'
```

### Dashboard
```bash
curl -X GET http://localhost:8000/api/dashboard \\
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## Comptes de test

Utilisez ces comptes pour tester l'API:

| Email | Mot de passe | Solde |
|-------|-------------|-------|
| amadou@example.com | password123 | 750,000 FCFA |
| fatou@example.com | password123 | 500,000 FCFA |
| ousmane@example.com | password123 | 1,000,000 FCFA |
| john@example.com | password123 | 300,000 FCFA |

## Filtres disponibles

### Paiements (`GET /api/payments`)
- `status`: pending, completed, failed, cancelled
- `payment_type_id`: ID du type de paiement
- `start_date`: Date de début (YYYY-MM-DD)
- `end_date`: Date de fin (YYYY-MM-DD)
- `month`: Mois (1-12)
- `year`: Année (YYYY)
- `search`: Recherche dans la description
- `per_page`: Nombre par page (défaut: 15)

Exemple:
```
GET /api/payments?status=completed&month=8&year=2025&per_page=10
```

## Structure de la base de données

### Tables principales
- **users**: Utilisateurs avec solde
- **payment_types**: Types de paiement (électricité, internet, etc.)
- **payments**: Paiements avec références et statuts
- **password_reset_tokens**: Réinitialisation mot de passe

### Relations
- User → hasMany → Payments
- PaymentType → hasMany → Payments
- Payment → belongsTo → User, PaymentType

## Déploiement

### Prérequis serveur
- PHP 8.2+ avec extensions
- MySQL/PostgreSQL
- Composer
- Serveur web (Apache/Nginx)

### Variables d'environnement importantes
```env
APP_ENV=production
APP_DEBUG=false
JWT_SECRET=your-jwt-secret
DB_*=your-database-config
```

### Commandes de déploiement
```bash
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan migrate --force
php artisan storage:link
```

## Tests

### Test manuel avec curl
```bash
# Tester la santé de l'API
curl http://localhost:8000/api/health

# Tester l'inscription
curl -X POST http://localhost:8000/api/auth/register \\
  -H "Content-Type: application/json" \\
  -d '{"name":"Test User","email":"test@test.com","password":"password123","password_confirmation":"password123"}'
```

## Sécurité

### Mesures implémentées
- ✅ **JWT Authentication** sécurisée
- ✅ **Validation des données** sur toutes les entrées
- ✅ **Hachage des mots de passe** avec bcrypt
- ✅ **Protection CSRF** Laravel
- ✅ **Sanitisation des uploads** (PDF/images uniquement)
- ✅ **Middleware d'authentification** sur routes protégées

### Recommandations production
- Utiliser HTTPS en production
- Configurer CORS correctement
- Limiter les tentatives de connexion
- Activer les logs de sécurité
- Utiliser des secrets forts pour JWT

## Support et documentation

### Logs
Les logs sont disponibles dans `storage/logs/laravel.log`

### Debug
En cas de problème, vérifiez:
1. Les logs Laravel
2. La configuration JWT
3. Les permissions de fichiers
4. La connexion base de données

### API Documentation
La documentation complète de l'API avec tous les endpoints, paramètres et exemples de réponses est générée automatiquement.

## Licence

MIT License - Libre d'utilisation pour projets personnels et commerciaux.

---

## Changelog

### Version 1.0.0 (Août 2025)
- ✅ Authentification JWT complète
- ✅ CRUD paiements avec filtres avancés
- ✅ Dashboard avec statistiques
- ✅ API de paiement simulée
- ✅ Upload de fichiers sécurisé
- ✅ Seeders avec données réalistes
- ✅ Documentation complète

---

**Développé pour DIOKO SAS - Test Technique Développeur**