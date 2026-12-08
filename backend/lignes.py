from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, ConfigDict
from sqlalchemy.orm import Session

from database import get_db
import models

router = APIRouter(prefix="/workshops", tags=["Lines"])


class LigneCreate(BaseModel):
    nom: str
    atelier_id: int


class LigneResponse(BaseModel):
    id: int
    nom: str
    atelier_id: int

    model_config = ConfigDict(from_attributes=True)


@router.post("/lines", response_model=LigneResponse, status_code=status.HTTP_201_CREATED)
def create_line(payload: LigneCreate, db: Session = Depends(get_db)):
    atelier = db.query(models.Atelier).filter(models.Atelier.id == payload.atelier_id).first()
    if not atelier:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Atelier avec id={payload.atelier_id} introuvable.",
        )

    nom_propre = payload.nom.strip()
    if not nom_propre:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Le nom de la ligne ne peut pas être vide.",
        )

    nouvelle_ligne = models.Ligne(nom=nom_propre, atelier_id=payload.atelier_id)
    db.add(nouvelle_ligne)
    db.commit()
    db.refresh(nouvelle_ligne)
    return nouvelle_ligne


@router.get("/lines", response_model=list[LigneResponse])
def list_lines(db: Session = Depends(get_db)):
    return db.query(models.Ligne).order_by(models.Ligne.id).all()