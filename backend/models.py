from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from database import Base

class Atelier(Base):
    __tablename__ = "ateliers"

    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(100), unique=True, index=True, nullable=False)
    description = Column(String, nullable=True)

    lignes = relationship("Ligne", back_populates="atelier", cascade="all, delete-orphan")

class Ligne(Base):
    __tablename__ = "lignes"

    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(100), nullable=False)
    atelier_id = Column(Integer, ForeignKey("ateliers.id"), nullable=False)

    atelier = relationship("Atelier", back_populates="lignes")
    postes = relationship("Poste", back_populates="ligne", cascade="all, delete-orphan")

class Poste(Base):
    __tablename__ = "postes"

    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(100), nullable=False)
    ligne_id = Column(Integer, ForeignKey("lignes.id"), nullable=False)

    ligne = relationship("Ligne", back_populates="postes")
    users = relationship("User", back_populates="poste") # Relation vers les opérateurs
    checklists = relationship("Checklist", back_populates="poste", cascade="all, delete-orphan") # Relation vers les checklists

class Checklist(Base):
    __tablename__ = "checklists"

    id = Column(Integer, primary_key=True, index=True)
    titre = Column(String(150), nullable=False)
    description = Column(String, nullable=True)
    poste_id = Column(Integer, ForeignKey("postes.id"), nullable=False)

    poste = relationship("Poste", back_populates="checklists")

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True, nullable=False)
    hashed_password = Column(String, nullable=False)
    role = Column(String(50), nullable=False) # Ex: ADMIN, AGENT_DE_MAITRISE, OPERATEUR
    
    # Clé étrangère pour lier un opérateur à un poste de travail précis (nullable pour l'admin/agent)
    poste_id = Column(Integer, ForeignKey("postes.id"), nullable=True)
    poste = relationship("Poste", back_populates="users")