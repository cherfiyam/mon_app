from database import SessionLocal
from models import User
from pwdlib import PasswordHash

hasher = PasswordHash.recommended()
db = SessionLocal()

# On cherche le compte ADMIN01
user = db.query(User).filter(User.badge == "ADMIN01").first()
if user:
    # On force un nouveau mot de passe simple et on active le compte
    user.password_hash = hasher.hash("Admin123456!")
    user.actif = True
    db.commit()
    print("SUCCÈS : Le mot de passe de ADMIN01 a été mis à jour à 'Admin123456!'")
else:
    print("ERREUR : Compte ADMIN01 introuvable en base.")
db.close()