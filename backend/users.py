from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from database import get_db
import models

router = APIRouter(prefix="/users", tags=["Utilisateurs"])


class UserCreate(BaseModel):
    username: str
    password: str
    role: str
    poste_id: Optional[int] = None


class UserResponse(BaseModel):
    id: int
    username: str
    role: str
    poste_id: Optional[int] = None

    class Config:
        from_attributes = True


@router.get("/", response_model=list[UserResponse])
@router.get("", response_model=list[UserResponse], include_in_schema=False)
def get_users(
    role: Optional[str] = Query(default=None),
    db: Session = Depends(get_db),
):
    query = db.query(models.User)
    if role and role.strip():
        query = query.filter(models.User.role == role.strip())
    return query.all()


@router.post("/", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
@router.post("", response_model=UserResponse, status_code=status.HTTP_201_CREATED, include_in_schema=False)
def create_user(payload: UserCreate, db: Session = Depends(get_db)):
    username_clean = payload.username.strip()
    role_clean = payload.role.strip()

    if not username_clean or not role_clean:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="username et role sont obligatoires",
        )

    existant = db.query(models.User).filter(models.User.username == username_clean).first()
    if existant:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Cet identifiant existe déjà",
        )

    # Si tu as une fonction de hachage dans auth.py (ex: auth.get_password_hash), tu peux l'utiliser ici
    nouveau_user = models.User(
        username=username_clean,
        hashed_password=payload.password,
        role=role_clean,
        poste_id=payload.poste_id,
    )
    db.add(nouveau_user)
    db.commit()
    db.refresh(nouveau_user)
    return nouveau_user 