# utils.py - Token generation and verification for password reset

from itsdangerous import URLSafeTimedSerializer
from flask import current_app

def generate_password_reset_token(email: str) -> str:
    """
    Generate a secure time-limited token for password reset.
    Token expires after PASSWORD_RESET_EXPIRATION seconds.
    """
    serializer = URLSafeTimedSerializer(current_app.config['SECRET_KEY'])
    token = serializer.dumps(email, salt=current_app.config['PASSWORD_RESET_SALT'])
    return token

def verify_password_reset_token(token: str, max_age: int = None) -> str:
    """
    Verify a password reset token and extract the email.
    Returns the email if token is valid, None if expired or invalid.
    
    Args:
        token: The reset token
        max_age: Override token expiration time in seconds
    
    Returns:
        Email address if valid, None otherwise
    """
    serializer = URLSafeTimedSerializer(current_app.config['SECRET_KEY'])
    max_age = max_age or current_app.config.get('PASSWORD_RESET_EXPIRATION', 3600)
    
    try:
        email = serializer.loads(
            token, 
            salt=current_app.config['PASSWORD_RESET_SALT'], 
            max_age=max_age
        )
        return email
    except Exception as e:
        print(f"Token verification failed: {str(e)}")
        return None
