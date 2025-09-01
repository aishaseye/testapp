# Tests API Payment Manager

## 🔗 URL de base
```
http://localhost:8000/api
```

## 1. ✅ Test de santé de l'API
```bash
curl http://localhost:8000/api/health
```

## 2. 👤 Inscription d'un nouvel utilisateur
```bash
curl -X POST http://localhost:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jean Dupont",
    "email": "jean@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }'
```

## 3. 🔐 Connexion utilisateur
```bash
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "amadou@example.com",
    "password": "password123"
  }'
```

## 4. 📊 Dashboard (avec token JWT)
```bash
# Remplacer YOUR_JWT_TOKEN par le token reçu lors de la connexion
curl -X GET http://localhost:8000/api/dashboard \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 5. 👤 Profil utilisateur
```bash
curl -X GET http://localhost:8000/api/auth/me \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 6. 💰 Liste des paiements
```bash
curl -X GET http://localhost:8000/api/payments \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 7. 💳 Créer un nouveau paiement
```bash
curl -X POST http://localhost:8000/api/payments \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "payment_type_id": 1,
    "description": "Facture électricité Septembre 2025",
    "amount": 85000
  }'
```

## 8. 🏷️ Liste des types de paiement
```bash
curl -X GET http://localhost:8000/api/payment-types \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 9. 🔄 Rafraîchir le token JWT
```bash
curl -X POST http://localhost:8000/api/auth/refresh \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 10. 🚪 Déconnexion
```bash
curl -X POST http://localhost:8000/api/auth/logout \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 📋 Comptes de test disponibles

| Email | Mot de passe | Solde |
|-------|-------------|-------|
| amadou@example.com | password123 | Variable |
| fatou@example.com | password123 | Variable |
| ousmane@example.com | password123 | Variable |
| john@example.com | password123 | Variable |

---

## 🔍 Filtres pour les paiements

### Filtrer par statut :
```bash
curl -X GET "http://localhost:8000/api/payments?status=completed" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Filtrer par mois :
```bash
curl -X GET "http://localhost:8000/api/payments?month=8&year=2025" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Recherche dans la description :
```bash
curl -X GET "http://localhost:8000/api/payments?search=électricité" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Pagination :
```bash
curl -X GET "http://localhost:8000/api/payments?per_page=5&page=2" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```