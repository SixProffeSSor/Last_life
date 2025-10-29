"""
Permission management utilities
"""
from fastapi import HTTPException, status


def check_permission(user: dict, required_permission: str) -> bool:
    """Check if user has required permission"""
    user_permissions = user.get("permissions", "user").split(",")
    
    # Admin has all permissions
    if "admin" in user_permissions:
        return True
    
    if required_permission not in user_permissions:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Permission denied. Required permission: {required_permission}"
        )
    
    return True


def has_permission(user: dict, permission: str) -> bool:
    """Check if user has a specific permission without raising exception"""
    user_permissions = user.get("permissions", "user").split(",")
    return permission in user_permissions or "admin" in user_permissions
