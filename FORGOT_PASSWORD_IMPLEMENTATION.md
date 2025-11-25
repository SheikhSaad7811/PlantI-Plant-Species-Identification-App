# Forgot Password Feature - Complete Implementation Guide

## Overview
Complete "Forgot Password" functionality has been implemented for your LeafSpec app. This includes:
- **Backend**: Flask routes for password reset request and password update
- **Frontend**: Flutter UI screens and API service integration

---

## 📁 Files Created/Modified

### Backend Files (for your Flask project)
1. `BACKEND_utils.py` - Token generation and verification utilities
2. `BACKEND_auth_routes.py` - Flask routes for forgot password flow
3. `FORGOT_PASSWORD_BACKEND_GUIDE.md` - Backend setup instructions

### Frontend Files (in LeafSpec app)
1. **`lib/services/password_reset_service.dart`** - API service for backend communication
2. **`lib/ui/screens/forgot_password.dart`** - Updated with reset request functionality
3. **`lib/ui/screens/reset_password.dart`** - NEW - Reset password confirmation screen

---

## 🔧 Backend Setup (Flask)

### Step 1: Install Dependencies
```bash
pip install itsdangerous
```

### Step 2: Copy Backend Code
Copy the following code from `BACKEND_utils.py` to your Flask project's `utils.py`:
```python
# Token generation and verification functions
```

Copy the routes from `BACKEND_auth_routes.py` to your Flask project's auth routes file.

### Step 3: Configuration
Add these to your Flask `config.py` or `app.py`:
```python
SECRET_KEY = "your-secret-key"  # Change to your actual secret
PASSWORD_RESET_SALT = "password-reset-salt"
PASSWORD_RESET_EXPIRATION = 3600  # 1 hour
```

### Step 4: Register Blueprint
In your main Flask app file:
```python
from auth_routes import auth_bp
app.register_blueprint(auth_bp)
```

### Step 5: Update User Model
Ensure your User model has:
```python
class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(255))
```

### Step 6: Connect Database
In the reset_password endpoint in `auth_routes.py`, uncomment these lines:
```python
user = User.query.filter_by(email=email).first()
if not user:
    return jsonify({"error": "User not found"}), 400

user.password_hash = generate_password_hash(new_password)
db.session.commit()
```

---

## 📱 Frontend Integration (Flutter)

### Already Implemented:
✅ `ForgotPasswordScreen` - User enters email
✅ `ResetPasswordScreen` - User enters token and new password
✅ `PasswordResetService` - Handles API calls

### How to Use:
1. Navigate to `ForgotPassword()` screen from your sign-in page
2. User enters email and taps "Reset Password"
3. Backend generates a token and prints it to console (development mode)
4. User copies the token and pastes it in `ResetPasswordScreen`
5. User enters new password and confirms
6. Password is updated successfully

---

## 🧪 Testing

### Test 1: Request Password Reset
```bash
curl -X POST http://localhost:5000/forgot_password \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com"}'
```

**Expected Response:**
```json
{
  "message": "If an account exists with this email, a password reset link has been sent"
}
```

**Check Flask Console:** You'll see something like:
```
============================================================
PASSWORD RESET REQUEST for: user@example.com
Token: eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...
Token expires in: 3600 seconds
============================================================
```

### Test 2: Reset Password
Copy the token from console output and run:
```bash
curl -X POST http://localhost:5000/reset_password \
  -H "Content-Type: application/json" \
  -d '{
    "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
    "new_password": "newpass123"
  }'
```

**Expected Response:**
```json
{
  "message": "Password reset successfully"
}
```

---

## 📲 Flutter Testing Steps

### Step 1: Run the App
```bash
flutter run
```

### Step 2: Navigate to Forgot Password
- From Login screen, tap "Forgot Password" link (if available)
- Or navigate directly to `ForgotPassword()` screen

### Step 3: Request Reset
1. Enter test email: `test@example.com`
2. Tap "Reset Password" button
3. See success message
4. Automatically navigates to reset password screen

### Step 4: Complete Reset
1. Enter the token (from Flask console output)
2. Enter new password (minimum 6 characters)
3. Confirm password
4. Tap "Reset Password" button
5. See success message and navigate back to login

---

## 🔐 Security Notes (Development vs Production)

### Current (Development):
- ✅ Tokens are printed to console for testing
- ✅ No email sending configured
- ✅ Basic validation only

### For Production:
- 🔒 Configure email sending (Gmail SMTP, SendGrid, etc.)
- 🔒 Remove console prints
- 🔒 Add rate limiting to forgot_password endpoint
- 🔒 Hash tokens in database for single-use enforcement
- 🔒 Use HTTPS for all API calls
- 🔒 Implement CORS properly
- 🔒 Store stronger SECRET_KEY (use environment variables)

---

## 📝 API Endpoints

### POST /forgot_password
**Request:**
```json
{
  "email": "user@example.com"
}
```

**Response (200):**
```json
{
  "message": "If an account exists with this email, a password reset link has been sent"
}
```

**Response (400):**
```json
{
  "error": "Email is required"
}
```

**Response (500):**
```json
{
  "error": "Failed to send reset email. Please try again later"
}
```

### POST /reset_password
**Request:**
```json
{
  "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
  "new_password": "newpassword123"
}
```

**Response (200):**
```json
{
  "message": "Password reset successfully"
}
```

**Response (400):**
```json
{
  "error": "Invalid or expired token"
}
```

---

## 🚀 Next Steps

1. **Backend Setup**: Follow the backend setup steps above
2. **Test with Postman**: Test the endpoints with the curl commands provided
3. **Link from Sign-in**: Add a "Forgot Password" link in your SignIn screen that navigates to ForgotPassword()
4. **Configure Email** (Optional): Set up email sending in production
5. **Test Full Flow**: Walk through the entire forgot password flow in the Flutter app

---

## ❓ Troubleshooting

### Token not appearing in console
- Check Flask terminal output
- Make sure you're hitting the `/forgot_password` endpoint
- Check API URL in `Constants.ip`

### "Token is required" error
- Copy the complete token from Flask console
- Make sure there are no extra spaces

### "Invalid or expired token" error
- Token might have expired (1 hour default)
- Request a new password reset

### Network error in Flutter
- Check if backend is running
- Verify `Constants.ip` is correct
- Check internet connection

---

## 📧 Email Configuration (Optional for Production)

To enable real email sending, update `BACKEND_auth_routes.py`:

```python
from flask_mail import Mail, Message

mail = Mail(app)

# Configure in config.py:
MAIL_SERVER = "smtp.gmail.com"
MAIL_PORT = 587
MAIL_USE_TLS = True
MAIL_USERNAME = "your-email@gmail.com"
MAIL_PASSWORD = "your-app-password"
MAIL_DEFAULT_SENDER = "noreply@yourdomain.com"

# Then uncomment in forgot_password():
send_password_reset_email(user.email, token)
```

---

## 📞 Support
If you encounter issues:
1. Check the error messages in console
2. Review the troubleshooting section
3. Verify all files are in correct locations
4. Ensure dependencies are installed

Happy coding! 🌿
