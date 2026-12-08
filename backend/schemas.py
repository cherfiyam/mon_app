from pydantic import BaseModel
from typing import Optional, List

# ==========================================
# SCHÉMAS CHECKLISTS
# ==========================================
class ChecklistCreate(BaseModel):
    titre: str
    description: Optional[str] = None
    poste_id: int

class ChecklistResponse(ChecklistCreate):
    id: int

    class Config:
        from_attributes = True


# ==========================================
# SCHÉMAS POSTES
# ==========================================
class PosteCreate(BaseModel):
    nom: str
    ligne_id: int

class PosteResponse(PosteCreate):
    id: int
    # 🔗 Ajout de la liste des checklists pour remonter l'arborescence
    checklists: List[ChecklistResponse] = []

    class Config:
        from_attributes = True


# ==========================================
# SCHÉMAS LIGNES
# ==========================================
class LigneCreate(BaseModel):
    nom: str
    atelier_id: int

class LigneResponse(LigneCreate):
    id: int
    # 🔗 Ajout de la liste des postes
    postes: List[PosteResponse] = []

    class Config:
        from_attributes = True


# ==========================================
# SCHÉMAS ATELIERS
# ==========================================
class AtelierCreate(BaseModel):
    nom: str
    description: Optional[str] = None

class AtelierResponse(AtelierCreate):
    id: int
    # 🔗 Ajout de la liste des lignes pour boucler toute la hiérarchie
    lignes: List[LigneResponse] = []

    class Config:
        from_attributes = True