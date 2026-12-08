from database import SessionLocal
from models import User
from pwdlib import PasswordHash

hasher = PasswordHash.recommended()
db = SessionLocal()

# Recherche de l'administrateur ADMIN01
admin = db.query(User).filter(User.badge == "ADMIN01").first()
if admin:
    admin.password_hash = hasher.hash("MonNouveauMotDePasse123!")
    admin.actif = True
    db.commit()
    print("Mot de passe administrateur mis à jour avec succès !")
else:
    print("Compte ADMIN01 introuvable.")
db.close()