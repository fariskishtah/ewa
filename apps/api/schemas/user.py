from pydantic import BaseModel, EmailStr
from datetime import datetime


class UserOut(BaseModel):
    id: str
    email: EmailStr
    full_name: str
    role: str
    is_active: bool
    is_verified: bool
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class LoginResponse(BaseModel):
    access_token: str
    token_type: str
    expires_in: int
    user: UserOut


class UserCreateRequest(BaseModel):
    email: EmailStr
    full_name: str
    password: str
    role: str


class UserUpdateStatusRequest(BaseModel):
    is_active: bool


class UserUpdateRoleRequest(BaseModel):
    role: str


class UserUpdateProfileRequest(BaseModel):
    full_name: str
    email: EmailStr


class UserResetPasswordRequest(BaseModel):
    new_password: str
