from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
import os

# Importations directes et explicites pour voir immédiatement s'il y a un souci
import auth
import ateliers
import users 
import models
import lignes 
from database import engine


# Crée les tables dans la base de données si elles n'existent pas
models.Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="Application Gestion Usine - Ateliers & Postes",
    version="1.0"
)

# Configuration CORS pour autoriser toutes les communications
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Autorise toutes les origines pour le développement local
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- ROUTE MAGIQUE : Sert directement votre index.html à la racine ---
@app.get("/")
def afficher_interface():
    """
    Sert le fichier index.html directement pour éviter les problèmes 
    de 'Failed to fetch' liés aux fichiers ouverts en local (file://).
    """
    fichier_html = "index.html"
    if os.path.exists(fichier_html):
        return FileResponse(fichier_html)
    return {
        "message": "API FastAPI opérationnelle !",
        "attention": "Le fichier index.html n'a pas été trouvé dans le même dossier que main.py."
    }

app.include_router(auth.router)
app.include_router(ateliers.router)
app.include_router(users.router)
app.include_router(lignes.router) 