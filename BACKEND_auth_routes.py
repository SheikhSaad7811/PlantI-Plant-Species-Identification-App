# auth_routes.py - Forgot Password Routes for Flask Backend

from flask import Blueprint, request, jsonify, current_app
from werkzeug.security import generate_password_hash
from utils import generate_password_reset_token, verify_password_reset_token

# Adjust these imports based on your project structure
# from models import User, db

auth_bp = Blueprint('auth', __name__)

# ============================================================================
# FORGOT PASSWORD ROUTE
# ============================================================================
@auth_bp.route('/forgot_password', methods=['POST'])
def forgot_password():
    """
    Request a password reset link.
    
    Request JSON:
    {
      "email": "user@example.com"
    }
    
    Response:
    {
      "message": "If an account exists with this email, a password reset link has been sent"
    }
    
    Error (400):
    {
      "error": "Email is required"
    }
    
    Error (500):
    {
      "error": "Failed to send reset email. Please try again later"
    }
    """
    try:
        data = request.get_json() or {}
        email = data.get('email', '').strip().lower()
        
        # Validation
        if not email:
            return jsonify({"error": "Email is required"}), 400
        
        # Check if user exists (IMPORTANT: do this silently to avoid user enumeration)
        # Uncomment and adjust based on your User model:
        # user = User.query.filter_by(email=email).first()
        # if not user:
        #     # Still return success to avoid revealing if email exists
        #     return jsonify({"message": "If an account exists with this email, a password reset link has been sent"}), 200
        
        # For now, assume user exists (replace with actual DB check)
        # In production, you would send an email here
        
        # Generate reset token
        token = generate_password_reset_token(email)
        
        # TODO: Send email with reset link
        # send_password_reset_email(email, token)
        
        # DEVELOPMENT: Print token to console (remove in production)
        print(f"\n{'='*60}")
        print(f"PASSWORD RESET REQUEST for: {email}")
        print(f"Token: {token}")
        print(f"Token expires in: {current_app.config.get('PASSWORD_RESET_EXPIRATION', 3600)} seconds")
        print(f"{'='*60}\n")
        
        # Always return same response (don't leak whether email exists)
        return jsonify({
            "message": "If an account exists with this email, a password reset link has been sent"
        }), 200
        
    except Exception as e:
        print(f"Error in forgot_password: {str(e)}")
        return jsonify({"error": "Failed to send reset email. Please try again later"}), 500


# ============================================================================
# RESET PASSWORD ROUTE
# ============================================================================
@auth_bp.route('/reset_password', methods=['POST'])
def reset_password():
    """
    Reset password using a valid token.
    
    Request JSON:
    {
      "token": "eyJ...",
      "new_password": "newpassword123"
    }
    
    Response:
    {
      "message": "Password reset successfully"
    }
    
    Error (400):
    {
      "error": "Invalid or expired token"
    }
    """
    try:
        data = request.get_json() or {}
        token = data.get('token', '').strip()
        new_password = data.get('new_password', '').strip()
        
        # Validation
        if not token or not new_password:
            return jsonify({"error": "Token and password are required"}), 400
        
        if len(new_password) < 6:
            return jsonify({"error": "Password must be at least 6 characters"}), 400
        
        # Verify token and get email
        email = verify_password_reset_token(token)
        if not email:
            return jsonify({"error": "Invalid or expired token"}), 400
        
        # Find user by email
        # Uncomment and adjust based on your User model:
        # user = User.query.filter_by(email=email).first()
        # if not user:
        #     return jsonify({"error": "User not found"}), 400
        
        # Update password
        # user.password_hash = generate_password_hash(new_password)
        # db.session.commit()
        
        # DEVELOPMENT: Print to console (remove in production)
        print(f"\n{'='*60}")
        print(f"PASSWORD RESET SUCCESS for: {email}")
        print(f"New password: {new_password}")
        print(f"{'='*60}\n")
        
        return jsonify({
            "message": "Password reset successfully"
        }), 200
        
    except Exception as e:
        print(f"Error in reset_password: {str(e)}")
        return jsonify({"error": "Failed to reset password"}), 500


# ============================================================================
# REGISTER THIS BLUEPRINT IN YOUR MAIN APP.PY
# ============================================================================
# In your main Flask app file (app.py or main.py):
#
# from auth_routes import auth_bp
# app.register_blueprint(auth_bp)
