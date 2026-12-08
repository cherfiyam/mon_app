from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session
from database import get_db
import models

# Initialisation du routeur sous le préfixe /workshops
router = APIRouter(prefix="/workshops", tags=["Ateliers, Lignes & Postes"])

# --- SCHÉMAS PYDANTIC ---

class AtelierCreate(BaseModel):
    nom: str
    description: str | None = None

class LigneCreate(BaseModel):
    nom: str
    atelier_id: int

class PosteCreate(BaseModel):
    nom: str
    ligne_id: int

class ChecklistCreate(BaseModel):
    titre: str
    description: str | None = None
    poste_id: int

class OperatorCreate(BaseModel):
    identifiant: str
    mot_de_passe: str
    role: str = "OPERATEUR"
    poste_id: int


# --- ENDPOINTS : ATELIERS ---

@router.post("/", status_code=status.HTTP_201_CREATED)
def create_atelier(atelier_in: AtelierCreate, db: Session = Depends(get_db)):
    new_atelier = models.Atelier(nom=atelier_in.nom, description=atelier_in.description)
    db.add(new_atelier)
    db.commit()
    db.refresh(new_atelier)
    return {"id": new_atelier.id, "nom": new_atelier.nom, "message": "Atelier créé avec succès"}


# --- ENDPOINTS : LIGNES ---

@router.post("/lines", status_code=status.HTTP_201_CREATED)
def create_ligne(ligne_in: LigneCreate, db: Session = Depends(get_db)):
    atelier = db.query(models.Atelier).filter(models.Atelier.id == ligne_in.atelier_id).first()
    if not atelier:
        raise HTTPException(status_code=404, detail="Atelier parent introuvable.")

    new_ligne = models.Ligne(nom=ligne_in.nom, atelier_id=ligne_in.atelier_id)
    db.add(new_ligne)
    db.commit()
    db.refresh(new_ligne)
    return {"id": new_ligne.id, "nom": new_ligne.nom, "atelier_id": new_ligne.atelier_id, "message": "Ligne créée avec succès"}


# --- ENDPOINTS : POSTES ---

@router.post("/posts", status_code=status.HTTP_201_CREATED)
def create_poste(poste_in: PosteCreate, db: Session = Depends(get_db)):
    ligne = db.query(models.Ligne).filter(models.Ligne.id == poste_in.ligne_id).first()
    if not ligne:
        raise HTTPException(status_code=404, detail="La ligne spécifiée n'existe pas.")

    new_poste = models.Poste(nom=poste_in.nom, ligne_id=poste_in.ligne_id)
    db.add(new_poste)
    db.commit()
    db.refresh(new_poste)
    return {"id": new_poste.id, "nom": new_poste.nom, "ligne_id": new_poste.ligne_id, "message": "Poste créé avec succès"}


# --- ENDPOINTS : CHECKLISTS ---

@router.post("/checklists", status_code=status.HTTP_201_CREATED)
def create_checklist(checklist_in: ChecklistCreate, db: Session = Depends(get_db)):
    poste = db.query(models.Poste).filter(models.Poste.id == checklist_in.poste_id).first()
    if not poste:
        raise HTTPException(status_code=404, detail="Poste de travail introuvable.")

    new_checklist = models.Checklist(
        titre=checklist_in.titre,
        description=checklist_in.description,
        poste_id=checklist_in.poste_id
    )
    db.add(new_checklist)
    db.commit()
    db.refresh(new_checklist)
    return {
        "id": new_checklist.id,
        "titre": new_checklist.titre,
        "poste_id": new_checklist.poste_id,
        "message": "Checklist créée et associée au poste avec succès."
    }


# --- ENDPOINTS : CRÉATION D'OPÉRATEUR PAR POSTE ---

@router.post("/operators", status_code=status.HTTP_201_CREATED)
def create_operator(op_in: OperatorCreate, db: Session = Depends(get_db)):
    existing_user = db.query(models.User).filter(models.User.username == op_in.identifiant).first()
    if existing_user:
        raise HTTPException(status_code=400, detail="Cet identifiant utilisateur existe déjà.")

    poste = db.query(models.Poste).filter(models.Poste.id == op_in.poste_id).first()
    if not poste:
        raise HTTPException(status_code=404, detail="Poste de travail introuvable.")

    new_operator = models.User(
        username=op_in.identifiant,
        hashed_password=op_in.mot_de_passe,
        role=op_in.role,
        poste_id=op_in.poste_id
    )
    db.add(new_operator)
    db.commit()
    db.refresh(new_operator)

    return {
        "id": new_operator.id,
        "identifiant": new_operator.username,
        "role": new_operator.role,
        "poste_id": new_operator.poste_id,
        "message": "Opérateur créé et rattaché au poste avec succès."
    }


# --- ENDPOINTS DE CONSULTATION (GET) ---

@router.get("/posts/{poste_id}/checklists", status_code=status.HTTP_200_OK)
def get_checklists_by_poste(poste_id: int, db: Session = Depends(get_db)):
    poste = db.query(models.Poste).filter(models.Poste.id == poste_id).first()
    if not poste:
        raise HTTPException(status_code=404, detail="Poste de travail introuvable.")
    
    return {
        "poste_id": poste.id,
        "poste_nom": poste.nom,
        "checklists": [
            {"id": c.id, "titre": c.titre, "description": c.description} 
            for c in poste.checklists
        ]
    }

@router.get("/posts/{poste_id}/operators", status_code=status.HTTP_200_OK)
def get_operators_by_poste(poste_id: int, db: Session = Depends(get_db)):
    poste = db.query(models.Poste).filter(models.Poste.id == poste_id).first()
    if not poste:
        raise HTTPException(status_code=404, detail="Poste de travail introuvable.")
    
    return {
        "poste_id": poste.id,
        "poste_nom": poste.nom,
        "operateurs": [
            {"id": u.id, "username": u.username, "role": u.role} 
            for u in poste.users
        ]
    }
# --- ENDPOINTS DE CONSULTATION (GET) ---
@router.get("/", status_code=status.HTTP_200_OK)
def get_ateliers(db: Session = Depends(get_db)):
    ateliers = db.query(models.Atelier).all()
    return [
        {"id": a.id, "nom": a.nom, "description": a.description}
        for a in ateliers
    ]

@router.get("/lines", status_code=status.HTTP_200_OK)
def get_lignes(db: Session = Depends(get_db)):
    lignes = db.query(models.Ligne).all()
    return [
        {"id": l.id, "nom": l.nom, "atelier_id": l.atelier_id}
        for l in lignes
    ]

@router.get("/posts", status_code=status.HTTP_200_OK)
def get_postes(db: Session = Depends(get_db)):
    postes = db.query(models.Poste).all()
    return [
        {"id": p.id, "nom": p.nom, "ligne_id": p.ligne_id}
        for p in postes
    ]