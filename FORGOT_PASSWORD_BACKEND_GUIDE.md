# Forgot Password Implementation Guide

## Backend Integration (Flask)

Use these files and code snippets to add forgot password functionality to your existing Flask backend.

### Step 1: Install Dependencies
```bash
pip install itsdangerous
```

### Step 2: Add Configuration (config.py or main app.py)
```python
import os
from datetime import timedelta

# Add these to your config class
SECRET_KEY = "your-secret-key"  # Use strong secret in production
PASSWORD_RESET_SALT = "password-reset-salt"
PASSWORD_RESET_EXPIRATION = 3600  # 1 hour in seconds
```

### Step 3: Add Token Generation & Verification (utils.py)
See `utils.py` in this directory.

### Step 4: Add Routes to Your Flask App
See `auth_routes.py` in this directory.

### Step 5: Update User Model
Make sure your User model includes:
```python
class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(255))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
```

## Testing

### Test 1: Request Password Reset
```bash
curl -X POST http://localhost:5000/forgot_password \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com"}'
```

Expected Response:
```json
{
  "message": "If an account exists with this email, a password reset link has been sent"
}
```

### Test 2: Reset Password (using token from console output)
```bash
curl -X POST http://localhost:5000/reset_password \
  -H "Content-Type: application/json" \
  -d '{"token": "eyJ...", "new_password": "newpass123"}'
```

Expected Response:
```json
{
  "message": "Password reset successfully"
}
```

## Notes
- Tokens are printed to console in development (check Flask console output)
- Tokens expire after 1 hour
- Same user can request multiple resets (previous tokens become invalid)
- Email sending is not implemented (tokens print to console instead)
